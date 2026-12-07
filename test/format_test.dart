import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/utils/format.dart';
import 'package:sahaba_admin/core/widgets/common_widgets.dart';
import 'package:sahaba_admin/features/plans/presentation/billing_labels.dart';

void main() {
  test('money: whole numbers drop the decimals, others keep two', () {
    expect(money(100), '100 ج.م');
    expect(money(100.0), '100 ج.م');
    expect(money('12.30'), '12.30 ج.م');
    expect(money(0), '0 ج.م');
    expect(money(null), '0 ج.م');
    expect(money('مش رقم'), '0 ج.م');
  });

  test('numOf reads numbers and falls back to zero', () {
    expect(numOf('7'), 7);
    expect(numOf(7.5), 7.5);
    expect(numOf(null), 0);
    expect(numOf('x'), 0);
  });

  test('dates: empty and broken values show a dash, real values use the app format', () {
    expect(dt(null), '-');
    expect(dt('مش تاريخ'), '-');
    expect(dOnly(null), '-');
    expect(dOnly('مش تاريخ'), '-');
    expect(dt('2026-12-04T10:00:00Z'), matches(RegExp(r'^\d{4}/\d{2}/\d{2}  \d{2}:\d{2}$')));
    expect(dOnly('2026-12-04T10:00:00Z'), matches(RegExp(r'^\d{4}/\d{2}/\d{2}$')));
  });

  test('store number and label', () {
    expect(storeNo({'short_no': 12}), '#12');
    expect(storeNo({}), '');
    expect(storeNo(null), '');
    expect(storeLabel({'short_no': 12, 'name': 'اختبار'}), '#12 · اختبار');
    expect(storeLabel({'name': 'من غير رقم'}), 'من غير رقم');
  });

  test('store search: a short number must match exactly, name and phone match by part', () {
    final r = {'short_no': 12, 'name': 'Test Store', 'phone': '01001234567'};
    expect(storeMatches(r, ''), isTrue);
    expect(storeMatches(r, '12'), isTrue);
    expect(storeMatches(r, '#12'), isTrue);
    expect(storeMatches(r, '999'), isFalse);
    expect(storeMatches(r, 'test'), isTrue);
    expect(storeMatches(r, '01001234567'), isTrue);
    expect(storeMatches(r, 'nope'), isFalse);
  });

  test('plan terms put the money parts in plain Arabic', () {
    expect(planTerms({'billing_type': 'flat_monthly', 'monthly_price': 100}), '100 ج.م / شهر');
    expect(planTerms({'billing_type': 'percent', 'commission_percent': 10}), '10% من كل طلب');
    expect(
        planTerms({'billing_type': 'percent_plus_fixed', 'commission_percent': 3, 'fixed_fee_per_order': 2}),
        '3% من كل طلب • + 2 ج.م على الطلب');
    expect(planTerms({'billing_type': 'percent'}), 'لسه من غير أرقام');
  });
}
