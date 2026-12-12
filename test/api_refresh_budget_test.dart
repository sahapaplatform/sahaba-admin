import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sahaba_admin/core/network/api.dart';

/// صف 808b (الجزء التاني): `_reqRaw` بينده `_doRefresh()` **قبل** ما يدخل حلقة
/// مهلة النداء، والتجديد نفسه بيعيد ٣ محاولات. فلو GoTrue سكت، القايمة كانت
/// تستنى التجديد كله قبل ما مهلة النداء تبدأ. الميزانية بتحط سقف للتجديد عند
/// نقطة الاستخدام: بعده النداء يمشي بالتوكن الحالي، ولو رد 401 المسار العادي
/// بياخد دوره.

http.Response _json(Object body, [int status = 200]) => http.Response(jsonEncode(body), status,
    headers: {'content-type': 'application/json; charset=utf-8'});

String _jwt() {
  String b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b64({'alg': 'HS256'})}.${b64({'aal': 'aal1'})}.sig';
}

/// توكن بيخلص فورًا: `_apply` بيخصم ٦٠ ثانية من `expires_in`، فـ٣٠ معناها إن
/// التوكن منتهي أول ما يتخزن — يعني أول نداء بعده محتاج تجديد.
http.Response _expiredSession() => _json({
      'access_token': _jwt(),
      'refresh_token': 'rt-old',
      'expires_in': 30,
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'rt': 'rt-old'});
    Api.onSessionExpired = null;
    Api.onMfaRequired = null;
    Api.crossTabRead = null;
    Api.crossTabWrite = null;
    await Api.i.logout();
    SharedPreferences.setMockInitialValues({'rt': 'rt-old'});
  });

  test('تحديث الجلسة المعلّق مايمسكش النداء أكتر من الميزانية', () async {
    // المحاولة الواحدة طويلة عمدًا: الميزانية هي اللي لازم تقفل النداء.
    Api.refreshTimeout = const Duration(seconds: 30);
    Api.refreshBudget = const Duration(milliseconds: 150);
    addTearDown(() {
      Api.refreshTimeout = const Duration(seconds: 15);
      Api.refreshBudget = const Duration(seconds: 20);
    });

    await http.runWithClient(() async {
      await Api.i.restore();
    }, () => MockClient((req) async => _expiredSession()));

    final sw = Stopwatch()..start();
    await http.runWithClient(() async {
      try {
        await Api.i.get('bundle');
      } catch (_) {
        // النداء بيمشي بالتوكن المنتهي والسيرفر بيرد 401 — المهم إنه مايعلّقش.
      }
    }, () => MockClient((req) async {
      if (req.url.path.contains('/auth/v1/token')) {
        await Completer<void>().future; // GoTrue سكت: مايردش أبدًا
      }
      return _json({'error': 'UNAUTHENTICATED'}, 401);
    }));
    sw.stop();

    expect(sw.elapsed, lessThan(const Duration(seconds: 5)),
        reason: 'النداء مايستناش التجديد المعلّق أكتر من الميزانية');
    expect(Api.i.signedIn, isTrue, reason: 'مهلة مش رفض قاطع: الجلسة تفضل');
  });
}
