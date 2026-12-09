import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahaba_admin/core/network/api.dart';

/// الجلسة ما تقعش غير لما السيرفر يقول إن الـrefresh token نفسه انتهى
/// (`invalid_grant` / `refresh_token_not_found`). أى 429 أو 5xx أو انقطاع أو
/// تعارض rotation بين تابين: الجلسة تفضل وتعيد المحاولة.

String _jwt(String aal) {
  String b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b64({'alg': 'HS256'})}.${b64({'aal': aal})}.sig';
}

http.Response _json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status,
    headers: {'content-type': 'application/json; charset=utf-8'});

http.Response _ok(String rt) =>
    _json({'access_token': _jwt('aal1'), 'refresh_token': rt, 'expires_in': 3600});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'rt': 'rt-old'});
    Api.onMfaRequired = null;
    Api.onSessionExpired = null;
    Api.crossTabRead = null;
    Api.crossTabWrite = null;
    await Api.i.logout();
    SharedPreferences.setMockInitialValues({'rt': 'rt-old'});
  });

  Future<int> restore(http.Response Function(int call) reply,
      {void Function()? onFirstCall}) async {
    var calls = 0;
    var expired = 0;
    Api.onSessionExpired = () => expired++;
    await http.runWithClient(() async {
      await Api.i.restore();
    }, () => MockClient((req) async {
          if (!req.url.path.contains('/auth/v1/token')) return _json({}, 404);
          final n = calls++;
          if (n == 0) onFirstCall?.call();
          return reply(n);
        }));
    return expired;
  }

  test('400 invalid_grant ⇒ الجلسة تنتهى والتوكن يتشال', () async {
    final expired = await restore((_) => _json({'error_code': 'invalid_grant'}, 400));
    expect(Api.i.signedIn, isFalse, reason: 'رفض قاطع معناها خروج');
    expect(expired, 1);
    final p = await SharedPreferences.getInstance();
    expect(p.getString('rt'), isNull);
  });

  test('refresh_token_not_found ⇒ نفس الحكم: خروج', () async {
    final expired = await restore((_) => _json({'error': 'refresh_token_not_found'}, 400));
    expect(Api.i.signedIn, isFalse);
    expect(expired, 1);
  });

  test('429 بعدين نجاح ⇒ الجلسة تفضل ومحدش يطلع برة', () async {
    final expired = await restore((n) => n == 0 ? _json({'msg': 'rate limited'}, 429) : _ok('rt-new'));
    expect(Api.i.signedIn, isTrue, reason: '429 عابر مش خروج');
    expect(expired, 0);
    final p = await SharedPreferences.getInstance();
    expect(p.getString('rt'), 'rt-new');
  });

  test('5xx على كل المحاولات ⇒ الجلسة تفضل عشان تعيد بعدين', () async {
    final expired = await restore((_) => _json({'msg': 'boom'}, 503));
    expect(Api.i.signedIn, isTrue);
    expect(expired, 0);
    final p = await SharedPreferences.getInstance();
    expect(p.getString('rt'), 'rt-old', reason: 'التوكن القديم لسه محفوظ');
  });

  test('400 غامض والتاب التانى لفّ التوكن ⇒ يستخدمه ويكمل من غير خروج', () async {
    String? mirror;
    Api.crossTabRead = (_) => mirror;
    final expired = await restore(
      (n) => n == 0 ? _json({'error': 'bad request'}, 400) : _ok('rt-new2'),
      onFirstCall: () => mirror = 'rt-rotated-by-other-tab',
    );
    expect(Api.i.signedIn, isTrue, reason: 'تعارض rotation مش خروج');
    expect(expired, 0);
    final p = await SharedPreferences.getInstance();
    expect(p.getString('rt'), 'rt-new2');
  });

  test('تاب تانى ماسك القفل ⇒ يستنى وما يحرقش التوكن', () async {
    final store = <String, String>{
      'sahaba.rt': 'rt-rotated-by-other-tab',
      'sahaba.rt.lock': '${DateTime.now().millisecondsSinceEpoch}:other',
    };
    Api.crossTabRead = (k) => store[k];
    Api.crossTabWrite = (k, v) async {
      if (v == null) {
        store.remove(k);
      } else {
        store[k] = v;
      }
    };
    var calls = 0;
    var expired = 0;
    Api.onSessionExpired = () => expired++;
    await http.runWithClient(() async {
      await Api.i.restore();
    }, () => MockClient((req) async {
          calls++;
          return _ok('rt-should-not-happen');
        }));
    expect(calls, 0, reason: 'ممنوع يعمل refresh والتوكن في تاب تانى');
    expect(expired, 0);
    expect(Api.i.signedIn, isTrue);
  });

  // صف 808b: نداء تحديث الجلسة كان من غير مهلة، فاتصال معلّق كان بيمسك الطلب
  // كله. دلوقتي ليه مهلة، والمهلة مش خروج — التوكن بيفضل.
  test('تحديث الجلسة المعلّق بيخلص بمهلة من غير ما يطلّع المستخدم', () async {
    Api.refreshTimeout = const Duration(milliseconds: 100);
    addTearDown(() => Api.refreshTimeout = const Duration(seconds: 15));
    var expired = 0;
    Api.onSessionExpired = () => expired++;
    final sw = Stopwatch()..start();
    await http.runWithClient(() async {
      await Api.i.restore();
    }, () => MockClient((req) async {
          await Completer<void>().future; // اتصال معلّق: مايردش أبدًا
          return _json({});
        }));
    sw.stop();
    expect(sw.elapsed, lessThan(const Duration(seconds: 10)), reason: 'المهلة لازم تقفل النداء');
    expect(expired, 0, reason: 'مهلة مش رفض قاطع');
    final p = await SharedPreferences.getInstance();
    expect(p.getString('rt'), 'rt-old', reason: 'التوكن بيفضل محفوظ');
  });
}
