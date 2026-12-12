import '../../../core/utils/format.dart';

/// `merchant_due` من `private.billing_summary_v2` (schema=v2 في `GET admin/billing`).
///
/// الأرقام كلها من السيرفر زي ما هي. القاعدة الوحيدة اللي هنا: مبيعات الأكل
/// المستحقة ناقص المستقطعات = الصافي (`net_to_merchant`)، و`ads_credit_due`
/// داخل المستقطعات بإشارتها — مش بيتزاد تاني فوقها.
class MerchantDue {
  const MerchantDue({
    required this.foodOwed,
    required this.deductions,
    required this.adsCreditDue,
    required this.cancelTripDue,
    required this.cancelPenaltyDue,
    required this.refundFoodDue,
    required this.netToMerchant,
    required this.paymentsTotal,
    required this.carriedTotal,
    required this.netAfterPayments,
    required this.ordersCounted,
    required this.cases,
    required this.otherChargesTotal,
  });

  final num foodOwed;
  final num deductions;
  final num adsCreditDue;
  final num cancelTripDue;
  final num cancelPenaltyDue;
  final num refundFoodDue;
  final num netToMerchant;
  final num paymentsTotal;
  final num carriedTotal;
  final num netAfterPayments;
  final int ordersCounted;

  /// حالة الدفع ← (food, commission, gateway, adjustment, net_to_merchant, orders).
  final Map<String, Map<String, num>> cases;
  final num otherChargesTotal;

  static num _n(dynamic v) => v is num ? v : (num.tryParse('${v ?? ''}') ?? 0);

  /// `null` لو الرد مفيهوش `merchant_due` — ساعتها الشاشة بتقول إن الرد قديم
  /// بدل ما ترجع تعرض أرقام v1 بصمت.
  static MerchantDue? from(dynamic raw) {
    if (raw is! Map) return null;
    final m = raw.cast<String, dynamic>();
    if (m['net_to_merchant'] == null && m['food_owed'] == null) return null;
    final cases = <String, Map<String, num>>{};
    final rawCases = m['cases'];
    if (rawCases is Map) {
      rawCases.forEach((k, v) {
        if (v is Map) {
          cases['$k'] = {
            'food': _n(v['food']),
            'commission': _n(v['commission']),
            'gateway': _n(v['gateway']),
            'adjustment': _n(v['adjustment']),
            'net_to_merchant': _n(v['net_to_merchant']),
            'orders': _n(v['orders']),
          };
        }
      });
    }
    final other = m['other_charges'];
    return MerchantDue(
      foodOwed: _n(m['food_owed']),
      deductions: _n(m['deductions']),
      adsCreditDue: _n(m['ads_credit_due']),
      cancelTripDue: _n(m['cancel_trip_due']),
      cancelPenaltyDue: _n(m['cancel_penalty_due']),
      refundFoodDue: _n(m['refund_food_due']),
      netToMerchant: _n(m['net_to_merchant']),
      paymentsTotal: _n(m['payments_total']),
      carriedTotal: _n(m['carried_total']),
      netAfterPayments: _n(m['net_after_payments']),
      ordersCounted: _n(m['orders_counted']).toInt(),
      cases: cases,
      otherChargesTotal: other is Map ? _n(other['total']) : 0,
    );
  }

  /// مبيعات الأكل ناقص المستقطعات = الصافي. لو مظبوطش، الشاشة لازم تقول كده.
  bool get reconciles => (foodOwed - deductions - netToMerchant).abs() < 0.01;

  /// الصافي من غير رصيد الإعلانات — ده اللي v2 كان بيقوله قبل إصلاح 2026-12-08
  /// (كان ناقص قيد `ads_credit`). `ads_credit_due` بالسالب، وداخل المستقطعات،
  /// فشيله من الحساب = الصافي + قيمته.
  num get netWithoutAdsCredit => netToMerchant + adsCreditDue;

  String get netText => money(netToMerchant);
}
