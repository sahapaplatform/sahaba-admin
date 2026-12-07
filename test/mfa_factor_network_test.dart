import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahaba_admin/core/network/api.dart';

/// فشل الشبكة وقت سؤال /auth/v1/user مايتعاملش كـ«مفيش MFA»:
/// لازم يطلع خطأ شبكة، والجلسة تفضل مكانها. 401 الحقيقى هو اللى يبقى «مفيش factor».

typedef _Handler = Future<http.Response> Function(String method, Uri url);

String _jwt(String aal) {
  String b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b64({'alg': 'HS256'})}.${b64({'aal': aal})}.sig';
}

http.Response _json(String body, [int status = 200]) => http.Response(body, status,
    headers: {'content-type': 'application/json; charset=utf-8'});

String _session() => jsonEncode({
      'access_token': _jwt('aal1'),
      'refresh_token': 'rt-2',
      'expires_in': 3600,
    });

String _factors({String id = 'factor-1', String name = 'تليفون'}) => jsonEncode({
      'factors': [
        {'id': id, 'status': 'verified', 'friendly_name': name}
      ]
    });

late _Handler _handler;

/// Api بيستخدم http.get/post، فبنحط MockClient فى الـzone بتاع http نفسه.
Future<T> _inZone<T>(Future<T> Function() body) =>
    http.runWithClient(body, () => MockClient((req) => _handler(req.method, req.url)));

Future<void> _signIn() async {
  SharedPreferences.setMockInitialValues({'rt': 'rt-1'});
  _handler = (m, u) async {
    if (u.path.contains('/auth/v1/token')) return _json(_session());
    return _json('{}', 401);
  };
  await Api.i.restore();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await _inZone(() => Api.i.logout());
    await _inZone(_signIn);
  });

  test('فشل شبكة فى /user مرتين ⇒ خطأ شبكة والجلسة باقية', () async {
    var calls = 0;
    await _inZone(() async {
      _handler = (m, u) async {
        if (u.path.contains('/auth/v1/user')) {
          calls++;
          throw const SocketException('down');
        }
        return _json(_session());
      };
      await expectLater(
        Api.i.pendingMfaFactor(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'network')),
      );
      expect(calls, 2, reason: 'محاولة واحدة + retry واحد');
      expect(Api.i.signedIn, isTrue, reason: 'فشل الشبكة ميعملش sign-out');
    });
  });

  test('نجاح بعد retry واحد ⇒ بيرجّع الـfactor الصح', () async {
    var calls = 0;
    await _inZone(() async {
      _handler = (m, u) async {
        if (u.path.contains('/auth/v1/user')) {
          calls++;
          if (calls == 1) throw const SocketException('blip');
          return _json(_factors());
        }
        return _json(_session());
      };
      expect(await Api.i.pendingMfaFactor(), 'factor-1');
      expect(calls, 2);
    });
  });

  test('verifiedFactor: فشل شبكة ⇒ خطأ شبكة مش null', () async {
    await _inZone(() async {
      _handler = (m, u) async {
        if (u.path.contains('/auth/v1/user')) throw const SocketException('down');
        return _json(_session());
      };
      await expectLater(
        Api.i.verifiedFactor(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'network')),
      );
      expect(Api.i.signedIn, isTrue);
    });
  });

  test('verifiedFactor: نجاح بعد retry واحد ⇒ بيرجّع العامل واسمه', () async {
    var calls = 0;
    await _inZone(() async {
      _handler = (m, u) async {
        if (u.path.contains('/auth/v1/user')) {
          calls++;
          if (calls == 1) throw const SocketException('blip');
          return _json(_factors(id: 'factor-9', name: 'آيفون'));
        }
        return _json(_session());
      };
      final f = await Api.i.verifiedFactor();
      expect(f?.id, 'factor-9');
      expect(f?.name, 'آيفون');
      expect(calls, 2);
    });
  });

  test('401 حقيقى من السيرفر ⇒ «مفيش factor» زى الأول', () async {
    await _inZone(() async {
      _handler = (m, u) async {
        if (u.path.contains('/auth/v1/user')) return _json('{}', 401);
        return _json(_session());
      };
      expect(await Api.i.pendingMfaFactor(), isNull);
      expect(await Api.i.verifiedFactor(), isNull);
      expect(Api.i.signedIn, isTrue);
    });
  });

  test('5xx بعد retry ⇒ خطأ شبكة مش «مفيش factor»', () async {
    var calls = 0;
    await _inZone(() async {
      _handler = (m, u) async {
        if (u.path.contains('/auth/v1/user')) {
          calls++;
          return _json('{}', 503);
        }
        return _json(_session());
      };
      await expectLater(
        Api.i.pendingMfaFactor(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'network')),
      );
      expect(calls, 2);
    });
  });
}
