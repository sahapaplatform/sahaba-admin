// رسالة الخطأ اللي بتوصل للأدمن: السيرفر لو بعت نص عربي، هو اللي بيتقال — مش
// ترجمة اللوحة للكود. ولو مفيش نص، بنترجم الكود من الخريطة.
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/api_errors.dart';
import 'package:sahaba_admin/core/network/api_exception.dart';

void main() {
  test('نص السيرفر بيغلب خريطة الأكواد', () {
    final e = ApiException('STORE_HAS_DUES', 403,
        hint: 'المتجر مش بيستقبل طلبات جديدة دلوقتي. جرّب تاني بعدين.');
    expect(e.message, 'المتجر مش بيستقبل طلبات جديدة دلوقتي. جرّب تاني بعدين.');
  });

  test('نص السيرفر الإنجليزي مابيتقالش — بنرجع للكود المترجم', () {
    final e = ApiException('PAYMENT_NOT_FOUND', 404, hint: 'Payment not found');
    expect(e.message, kApiErrorsAr['PAYMENT_NOT_FOUND']);
  });

  test('من غير نص: الكود المترجم', () {
    expect(ApiException('REFUND_ALREADY_REQUESTED', 409).message,
        kApiErrorsAr['REFUND_ALREADY_REQUESTED']);
    expect(ApiException('CLOSURE_REASON_REQUIRED', 400).message,
        kApiErrorsAr['CLOSURE_REASON_REQUIRED']);
  });

  test('كود مش معروف: جملة عربي فيها الكود، مش «خطأ: CODE»', () {
    final m = ApiException('SOMETHING_NEW', 400).message;
    expect(m.contains('SOMETHING_NEW'), isTrue);
    expect(m.contains('خطأ: SOMETHING_NEW'), isFalse);
  });

  test('الأكواد التمانية اللي اتطلبت كلها ليها نص', () {
    for (final c in [
      'REFUND_ALREADY_PENDING',
      'REFUND_ALREADY_REQUESTED',
      'PAYMENT_REFERENCE_DUPLICATE',
      'PAYMENT_NOT_FOUND',
      'CLOSURE_REASON_REQUIRED',
      'INTERNAL',
      'NOT_ADMIN',
      'INVALID_JSON',
    ]) {
      expect(kApiErrorsAr[c], isNotNull, reason: c);
      expect(ApiException(c, 400).message, isNot('خطأ: $c'), reason: c);
    }
  });
}
