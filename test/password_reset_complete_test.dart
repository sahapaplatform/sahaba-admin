import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahaba_admin/core/network/api.dart';

/// حفظ كلمة السر من لينك الاستعادة: لازم يفرّق بين تلات حالات مختلفة خالص
/// كانوا كلهم بيطلعوا «اللينك منتهى»:
///   1) اللينك فعلًا بايظ/مستخدم        ⇒ RESET_LINK_EXPIRED
///   2) الحساب عليه تحقق بخطوتين (aal1) ⇒ MFA_NEEDED + الكود يكمّل الحفظ
///   3) السيرفر/الشبكة واقعين            ⇒ SERVER_ERROR / network

String _jwt(String aal) {
  String b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b64({'alg': 'HS256'})}.${b64({'aal': aal})}.sig';
}

http.Response _json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status,
    headers: {'content-type': 'application/json; charset=utf-8'});

/// تسجيل كل النداءات عشان نتأكد بالتوكن اللى اتبعت فعلًا.
class _Calls {
  final puts = <String>[];
  final verifies = <String>[];
  int tokenCalls = 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = _Calls();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Api.onMfaRequired = null;
    Api.onSessionExpired = null;
    await Api.i.logout();
    calls.puts.clear();
    calls.verifies.clear();
    calls.tokenCalls = 0;
  });

  /// [putResponse] رد PUT /auth/v1/user، و[withFactor] لو الحساب عليه عامل مفعّل.
  Future<void> run(
    Future<void> Function() body, {
    required http.Response Function() putResponse,
    bool withFactor = false,
  }) =>
      http.runWithClient(body, () => MockClient((req) async {
            final p = req.url.path;
            final auth = req.headers['authorization'] ?? '';
            if (p.endsWith('/auth/v1/user') && req.method == 'PUT') {
              calls.puts.add(auth);
              return putResponse();
            }
            if (p.endsWith('/auth/v1/user')) {
              // جلسة الاستعادة: العامل المفعّل على الحساب.
              return _json({
                'id': 'u-1',
                'factors': withFactor
                    ? [
                        {'id': 'f-1', 'status': 'verified', 'factor_type': 'totp'}
                      ]
                    : <Object>[],
              });
            }
            if (p.contains('/factors/') && p.endsWith('/challenge')) {
              return _json({'id': 'ch-1'});
            }
            if (p.contains('/factors/') && p.endsWith('/verify')) {
              calls.verifies.add(req.body);
              final code = (jsonDecode(req.body) as Map)['code'] as String;
              if (code != '123456') return _json({'msg': 'Invalid TOTP code entered'}, 422);
              return _json({
                'access_token': _jwt('aal2'),
                'refresh_token': 'rt-aal2',
                'expires_in': 3600,
                'token_type': 'bearer',
              });
            }
            if (p.contains('/auth/v1/token')) {
              calls.tokenCalls++;
              return _json({
                'access_token': _jwt('aal2'),
                'refresh_token': 'rt-1',
                'expires_in': 3600,
                'token_type': 'bearer',
              });
            }
            // نداء الأدمن (verifyAdmin) وباقى المسارات.
            return _json({'item': <String, dynamic>{}});
          }));

  test('200 ⇒ اتحفظت، والـPUT اتبعت بتوكن اللينك، وبعدها دخول جديد', () async {
    await run(() async {
      await Api.i.completePasswordReset(accessToken: 'rec-token', newPassword: 'StrongPass123!');
      expect(calls.puts, ['Bearer rec-token']);
      expect(calls.tokenCalls, 1, reason: 'بعد الحفظ بندخل دخول جديد زى أى تسجيل دخول');
    }, putResponse: () => _json({'id': 'u-1', 'email': 'admin@example.com'}));
  });

  test('401 insufficient_aal ⇒ MFA_NEEDED مش «اللينك منتهى»', () async {
    await run(() async {
      await expectLater(
        Api.i.completePasswordReset(accessToken: 'rec-token', newPassword: 'StrongPass123!'),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'MFA_NEEDED')
            .having((e) => e.message, 'message', contains('تحقق بخطوتين'))),
      );
    }, putResponse: () => _json({
          'code': 401,
          'error_code': 'insufficient_aal',
          'msg': 'AAL2 session is required to update email or password when MFA is enabled.',
        }, 401));
  });

  test('401 توكن بايظ ⇒ RESET_LINK_EXPIRED', () async {
    await run(() async {
      await expectLater(
        Api.i.completePasswordReset(accessToken: 'rec-token', newPassword: 'StrongPass123!'),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'RESET_LINK_EXPIRED')
            .having((e) => e.message, 'message', contains('منتهي'))),
      );
    }, putResponse: () => _json({'error_code': 'invalid_token', 'msg': 'token is expired'}, 401));
  });

  test('500 ⇒ SERVER_ERROR برسالة سيرفر مش رسالة لينك', () async {
    await run(() async {
      await expectLater(
        Api.i.completePasswordReset(accessToken: 'rec-token', newPassword: 'StrongPass123!'),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'SERVER_ERROR')
            .having((e) => e.message, 'message', contains('السيرفر'))),
      );
    }, putResponse: () => _json({'msg': 'boom'}, 500));
  });

  test('مفيش رد خالص ⇒ network', () async {
    await http.runWithClient(() async {
      await expectLater(
        Api.i.completePasswordReset(accessToken: 'rec-token', newPassword: 'StrongPass123!'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'network')),
      );
    }, () => MockClient((req) async => throw http.ClientException('offline')));
  });

  test('بكود تحقق: الجلسة بتترفع لـaal2 والـPUT بيمشى بالتوكن الجديد', () async {
    await run(() async {
      await Api.i.completePasswordReset(
        accessToken: 'rec-token',
        newPassword: 'StrongPass123!',
        mfaCode: '123456',
      );
      expect(calls.puts.length, 1);
      expect(calls.puts.single, 'Bearer ${_jwt('aal2')}',
          reason: 'كلمة السر تتكتب بجلسة aal2، مش بتوكن اللينك aal1');
      expect(calls.verifies.single, contains('123456'));
      expect(calls.tokenCalls, 1);
    }, putResponse: () => _json({'id': 'u-1', 'email': 'admin@example.com'}), withFactor: true);
  });

  test('كود غلط ⇒ MFA_CODE_WRONG ومفيش PUT خالص', () async {
    await run(() async {
      await expectLater(
        Api.i.completePasswordReset(
          accessToken: 'rec-token',
          newPassword: 'StrongPass123!',
          mfaCode: '000000',
        ),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'MFA_CODE_WRONG')
            .having((e) => e.message, 'message', contains('الكود غلط'))),
      );
      expect(calls.puts, isEmpty);
    }, putResponse: () => _json({'id': 'u-1', 'email': 'admin@example.com'}), withFactor: true);
  });

  test('كود تحقق لكن جلسة اللينك بايظة ⇒ RESET_LINK_EXPIRED مش «مشكلة تحقق»', () async {
    await http.runWithClient(() async {
      await expectLater(
        Api.i.completePasswordReset(
          accessToken: 'rec-token',
          newPassword: 'StrongPass123!',
          mfaCode: '123456',
        ),
        throwsA(isA<ApiException>()
            .having((e) => e.code, 'code', 'RESET_LINK_EXPIRED')
            .having((e) => e.message, 'message', contains('منتهي'))),
      );
    }, () => MockClient((req) async {
      // قراءة العامل بتوكن اللينك بترجع 401: اللينك نفسه مبقاش صالح.
      if (req.url.path.endsWith('/auth/v1/user')) {
        return _json({'error_code': 'invalid_token', 'msg': 'token is expired'}, 401);
      }
      return _json({'msg': 'unexpected'}, 500);
    }));
  });
}
