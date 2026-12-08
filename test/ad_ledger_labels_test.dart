import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/ads/domain/ad_ledger_labels.dart';

void main() {
  test('أنواع قيود دفتر الإعلانات بتطلع عربي', () {
    expect(adLedgerKindLabel('funding'), kAdKindFunding);
    expect(adLedgerKindLabel('daily_charge'), kAdKindDailyCharge);
    expect(adLedgerKindLabel('refund'), kAdKindRefund);
    expect(adLedgerKindLabel('adjustment'), kAdKindAdjustment);
  });

  test('النوع المش معروف بيظهر زي ما هو بدل ما يبقى فاضي', () {
    expect(adLedgerKindLabel('some_new_kind'), 'some_new_kind');
  });

  test('النوع الفاضي بيرجع نص فاضي', () {
    expect(adLedgerKindLabel(null), '');
    expect(adLedgerKindLabel(''), '');
  });
}
