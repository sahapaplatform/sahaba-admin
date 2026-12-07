import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahaba_admin/core/network/api.dart';

/// 401 MFA_REQUIRED من سيرفر الأدمن مش جلسة ميتة: لازم يطلع ApiException
/// بكود MFA_REQUIRED والجلسة تفضل، والبوابة (onMfaRequired) تتنادى مرة واحدة.
/// أى 401 تانى (جلسة بايظة فعلًا) لازم يفضل يعمل sign-out زى الأول.

String _jwt(String aal) {
  String b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b64({'alg': 'HS256'})}.${b64({'aal': aal})}.sig';
}

http.Response _json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status,
    headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Api.onMfaRequired = null;
    Api.onSessionExpired = null;
  });

  Future<void> run(Future<void> Function() body, {required String adminError}) =>
      http.runWithClient(body, () => MockClient((req) async {
            final p = req.url.path;
            if (p.contains('/auth/v1/token')) {
              return _json({'access_token': _jwt('aal1'), 'refresh_token': 'rt-1', 'expires_in': 3600});
            }
            if (p.endsWith('/auth/v1/user')) return _json({'msg': 'no'}, 401);
            if (p.endsWith('/restaurants')) return _json({'error': adminError}, 401);
            return _json({}, 404);
          }));

  test('401 MFA_REQUIRED ⇒ كود MFA_REQUIRED والجلسة باقية والبوابة بتتنادى', () async {
    var gate = 0;
    Api.onMfaRequired = () => gate++;
    await run(() async {
      await expectLater(
        Api.i.login('a@b.c', 'pw'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'MFA_REQUIRED')),
      );
      expect(Api.i.signedIn, isTrue, reason: 'ممنوع sign-out على MFA_REQUIRED');
      expect(gate, 1);
    }, adminError: 'MFA_REQUIRED');
  });

  test('401 تانى من غير MFA ⇒ جلسة منتهية زى الأول', () async {
    var gate = 0;
    Api.onMfaRequired = () => gate++;
    await run(() async {
      await expectLater(
        Api.i.login('a@b.c', 'pw'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'UNAUTHENTICATED')),
      );
      expect(Api.i.signedIn, isFalse);
      expect(gate, 0);
    }, adminError: 'UNAUTHENTICATED');
  });
}
