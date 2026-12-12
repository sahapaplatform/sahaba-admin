import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/features/billing/domain/merchant_due.dart';

/// الرد الحقيقي للمتجر #11 (`GET admin/billing?restaurant_id=eb1c0af7…&schema=v2`،
/// شهر 2026-12). `balance` بتاع v1 = −241.57، والصافي في v2 = 241.57، والفرق
/// بينه وبين الصافي من غير رصيد الإعلانات = 80.00 بالظبط (قيد `ads_credit`).
void main() {
  final raw = <String, dynamic>{
    'balance': -241.57,
    'merchant_due': {
      'food_owed': 530.5,
      'deductions': 288.93,
      'cancel_trip_due': 0,
      'cancel_penalty_due': 0,
      'refund_food_due': 90.12,
      'ads_credit_due': -80,
      'net_to_merchant': 241.57,
      'payments_total': 0,
      'carried_total': 0,
      'net_after_payments': 241.57,
      'orders_counted': 42,
      'cases': {
        'partner_cash': {'food': 140, 'commission': 7, 'gateway': 0, 'adjustment': 0, 'net_to_merchant': 133, 'orders': 1},
        'regular_cash': {'food': 0, 'commission': 190.78, 'gateway': 0, 'adjustment': 57.6, 'net_to_merchant': -248.38, 'orders': 39},
        'regular_electronic': {'food': 220, 'commission': 11, 'gateway': 12.43, 'adjustment': 0, 'net_to_merchant': 196.57, 'orders': 2},
        'unspecified': {'food': 0, 'commission': 0, 'gateway': 0, 'adjustment': 0, 'net_to_merchant': 0, 'orders': 0},
      },
      'other_charges': {'count': 4, 'total': -266.38},
    },
  };

  test('المكوّنات بتجمع على الصافي', () {
    final d = MerchantDue.from(raw['merchant_due'])!;
    expect(d.foodOwed, 530.5);
    expect(d.deductions, 288.93);
    expect(d.netToMerchant, 241.57);
    expect(d.reconciles, isTrue, reason: 'مبيعات الأكل ناقص المستقطعات لازم تساوي الصافي');
  });

  test('رصيد الإعلانات داخل المستقطعات، وفرقه ٨٠ على الصافي', () {
    final d = MerchantDue.from(raw['merchant_due'])!;
    expect(d.adsCreditDue, -80);
    // من غير القيد ده الصافي كان بيطلع 161.57 — نفس رقم v2 قبل إصلاح 2026-12-08.
    expect(d.netWithoutAdsCredit, closeTo(161.57, 0.001));
    expect((d.netToMerchant - d.netWithoutAdsCredit).abs(), closeTo(80.00, 0.001));
    // ونفس الصافي اللي v1 بيقوله بإشارة معاكسة.
    expect(-(raw['balance'] as num), closeTo(d.netToMerchant, 0.001));
  });

  test('الحالات بتتقرا كلها بأرقامها', () {
    final d = MerchantDue.from(raw['merchant_due'])!;
    expect(d.cases.length, 4);
    expect(d.cases['regular_cash']!['orders'], 39);
    expect(d.cases['regular_electronic']!['gateway'], 12.43);
    expect(d.ordersCounted, 42);
    expect(d.otherChargesTotal, -266.38);
  });

  test('رد قديم مفيهوش merchant_due بيرجع null مش أرقام v1', () {
    expect(MerchantDue.from(null), isNull);
    expect(MerchantDue.from({'balance': -241.57}), isNull);
  });

  // المتجر #7 (SheepBurger) ديسمبر 2026 — رد الـAPI الحقيقي: مفيش فلوس أكل
  // مستحقة (الطلبين كاش اتقبضوا عند المتجر)، والمستقطعات صافيها سالب لأن رصيد
  // الإعلانات المحوّل (−135) أكبر من الرسوم (9.60)، فالصافي رصيد لصالح المتجر.
  test('كشف #7: صافي المستقطعات رصيد لصالح المتجر والكشف متسق', () {
    final d = MerchantDue.from({
      'food_owed': 0,
      'deductions': -125.4,
      'ads_credit_due': -135,
      'cancel_trip_due': 0,
      'cancel_penalty_due': 0,
      'refund_food_due': 0,
      'net_to_merchant': 125.4,
      'payments_total': 0,
      'carried_total': 0,
      'net_after_payments': 125.4,
      'orders_counted': 2,
      'cases': {
        'regular_cash': {'food': 0, 'commission': 0, 'gateway': 0, 'adjustment': 9.6, 'net_to_merchant': -9.6, 'orders': 2},
      },
    })!;
    expect(d.reconciles, isTrue);
    // اللي بيتعرض في سطر «صافي المستقطعات» = -deductions، وده موجب = رصيد ليه.
    expect(-d.deductions, closeTo(125.4, 0.001));
    expect(d.netToMerchant, closeTo(125.4, 0.001));
  });
}
