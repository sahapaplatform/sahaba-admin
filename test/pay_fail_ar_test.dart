import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';

/// أسباب فشل بوابة الدفع لازم تطلع عربي. الكود الإنجليزي الخام كان بيظهر
/// للأدمن على سجل المدفوعات (AUTHENTICATION_NOT_SUPPORTED / superseded / …).
void main() {
  test('كل كود في الخريطة ليه نص عربي مفيهوش كود إنجليزي', () {
    kPayFailAr.forEach((code, text) {
      expect(text.trim(), isNotEmpty, reason: code);
      expect(RegExp(r'[A-Za-z]{4,}').hasMatch(text), isFalse, reason: '$code -> $text');
    });
  });

  test('أسباب Paymob الشائعة مترجمة', () {
    expect(kPayFailAr['AUTHENTICATION_NOT_SUPPORTED'], contains('3DS'));
    expect(kPayFailAr['INSUFFICIENT_FUNDS'], contains('الرصيد'));
    expect(kPayFailAr['superseded'], contains('محاولة أحدث'));
    expect(kPayFailAr['Receiver is not registered'], contains('المحفظة'));
  });

  test('الكود اللي مش في الخريطة بياخد نص مفهوم مش الكود', () {
    expect(RegExp(r'[A-Za-z]{4,}').hasMatch(kPayFailUnknown), isFalse);
    expect(kPayFailUnknown.trim(), isNotEmpty);
  });
}
