import '../../../core/constants/app_strings.dart';

/// أسماء أنواع قيود دفتر الإعلانات بالعربي.
///
/// الأنواع اللي الداتابيز بتسمح بيها في `public.ad_ledger.kind`:
/// `funding` و`daily_charge` و`refund` و`adjustment`.
const _adLedgerKinds = <String, String>{
  'funding': kAdKindFunding,
  'daily_charge': kAdKindDailyCharge,
  'refund': kAdKindRefund,
  'adjustment': kAdKindAdjustment,
};

/// اسم نوع القيد بالعربي. أي نوع مش معروف بيرجع زي ما هو
/// (أحسن من إن الصف يطلع فاضي)، والنوع الفاضي بيرجع نص فاضي.
String adLedgerKindLabel(Object? kind) {
  final k = (kind ?? '').toString().trim();
  if (k.isEmpty) return '';
  return _adLedgerKinds[k] ?? k;
}
