import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/network/api_exception.dart';

/// رسائل الأخطاء: مفيش كود إنجليزي خام يوصل للشغّال على اللوحة.
/// شكوى جولة الاختبار: «خطأ: ADS_NOT_ENABLED» ظهر للمستخدم بدل سبب مفهوم.
void main() {
  test('ADS_NOT_ENABLED: رسالة عربي بتقول السبب الحقيقي', () {
    final e = ApiException('ADS_NOT_ENABLED', 409);
    expect(e.message,
        'الإعلانات مش مفعّلة للمتجر ده — فعّلها من بيانات المتجر (سويتش الإعلانات) الأول');
  });

  test('ACTIVE_CAMPAIGN_EXISTS: بتقول إن فيه حملة شغالة', () {
    final e = ApiException('ACTIVE_CAMPAIGN_EXISTS', 409);
    expect(e.message.contains('حملة شغالة'), isTrue);
  });

  test('أكواد الإعلانات التانية كلها عربي', () {
    for (final code in [
      'ADS_MIN_DAYS',
      'ADS_MAX_DAYS',
      'CAMPAIGN_NOT_PENDING',
      'CATEGORY_NOT_FOR_STORE',
      'ACCOUNT_DUE',
      'ACCOUNT_EXPIRED',
      'ADMIN_ONLY_FIELD',
    ]) {
      final m = ApiException(code, 422).message;
      expect(RegExp(r'[\u0600-\u06FF]').hasMatch(m), isTrue, reason: code);
      expect(m.contains(code), isFalse, reason: code);
    }
  });

  test('كود مجهول: جملة عربي والكود جواها، مش «خطأ: CODE»', () {
    final m = ApiException('SOMETHING_NEW', 400).message;
    expect(m.startsWith('خطأ:'), isFalse);
    expect(m.contains('SOMETHING_NEW'), isTrue);
    expect(RegExp(r'[\u0600-\u06FF]').hasMatch(m), isTrue);
  });

  test('hint عربي من السيرفر بيكسب', () {
    final e = ApiException('SOMETHING_NEW', 400, hint: 'المتجر مقفول دلوقتي');
    expect(e.message, 'المتجر مقفول دلوقتي');
  });
}
