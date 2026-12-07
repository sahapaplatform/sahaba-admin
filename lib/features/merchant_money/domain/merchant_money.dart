import '../../../core/constants/app_strings.dart';

/// اتجاه حركة الفلوس بين التاجر والمنصة.
///
/// مفيش اتجاه افتراضي (قرار ٧ ديسمبر): الزرار اللي بيتضغط هو اللي بيحدد الاتجاه،
/// والاتجاه بيتبعت للـAPI صريح — الـAPI نفسها بترفض الطلب من غير اتجاه.
const kMoneyDirMerchantToSahaba = 'merchant_to_sahaba';
const kMoneyDirSahabaToMerchant = 'sahaba_to_merchant';

/// طرق السداد المقبولة في الـAPI (نفس القايمة، مفيش زيادة ولا نقصان).
const moneyMethods = <String, String>{
  'bank_transfer': kMoneyMethodBank,
  'vodafone_cash': kMoneyMethodWallet,
  'cash_office': kMoneyMethodCash,
  'other': kMoneyMethodOther,
};

String moneyDirectionLabel(String dir) =>
    dir == kMoneyDirSahabaToMerchant ? kMoneyDirToMerchantLabel : kMoneyDirToSahabaLabel;

/// سهم الاتجاه: «دفعنا للتاجر» = فلوس رايحة للتاجر.
String moneyDirectionArrow(String dir) => dir == kMoneyDirSahabaToMerchant ? '→' : '←';

/// تحقق فورم السداد. بيرجّع خريطة حقل→رسالة، وفاضية معناها تمام.
///
/// المرجع إلزامي دايمًا: مفيش حفظ من غير مرجع، عشان أي حركة تتطابق مع كشف
/// البنك/المحفظة. الاتجاه مش هنا — جاي من الزرار.
Map<String, String> validatePaymentDraft({
  required String amount,
  required String reference,
  required String paidAt,
}) {
  final errs = <String, String>{};
  final a = num.tryParse(amount.trim());
  if (a == null || a <= 0) errs['amount'] = kMoneyAmountInvalid;
  final ref = reference.trim();
  if (ref.isEmpty) {
    errs['reference'] = kMoneyReferenceRequired;
  } else if (ref.length > 120) {
    errs['reference'] = kMoneyReferenceTooLong;
  }
  final d = paidAt.trim();
  if (d.isNotEmpty && DateTime.tryParse(d) == null) errs['paidAt'] = kMoneyDateInvalid;
  return errs;
}

/// تحقق فورم الترحيل: مبلغ موجب + شهر بصيغة YYYY-MM.
Map<String, String> validateCarryDraft({required String amount, required String period}) {
  final errs = <String, String>{};
  final a = num.tryParse(amount.trim());
  if (a == null || a <= 0) errs['amount'] = kMoneyAmountInvalid;
  final p = period.trim();
  if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(p)) errs['period'] = kMoneyPeriodInvalid;
  return errs;
}

/// رسايل أخطاء الـAPI بالعربي. الكود اللي مش معروف بيرجع زي ما هو.
String moneyErrText(Object e) {
  final raw = '$e';
  if (raw.contains('PAYMENT_REFERENCE_DUPLICATE')) return kMoneyDuplicateReference;
  if (raw.contains('CARRY_ALREADY_EXISTS')) return kMoneyCarryExists;
  if (raw.contains('PAYMENT_DIRECTION_REQUIRED')) return kMoneyDirectionRequired;
  return raw;
}
