import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/theme/app_colors.dart';
import '../../billing/presentation/billing_page.dart' show kMonthsAr;

/// تقرير «دخل المنصة»: كروت الشهر الحالى واللى قبله، وتحته كل شهر بسطوره
/// (عمولة، اشتراكات، توصيل، رسوم عملاء، سالب أجر مندوبين، والصافى) عشان لو
/// الرقم نزل يبان سببه. قراءة بس، والبيانات جاية جاهزة من private.report_platform_income.
///
/// اتفصل من reports_page.dart عشان يبقى قابل للعرض لوحده فى تست السكرين شوت.
class PlatformIncomeReport extends StatelessWidget {
  const PlatformIncomeReport({super.key, required this.months});

  /// الشهور كما هى من الـapi، أى ترتيب — بنرتبها الأحدث الأول هنا.
  final List<Map<String, dynamic>> months;

  Widget _row(String title, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final ms = [...months]..sort((a, b) => '${b['month']}'.compareTo('${a['month']}'));
    final cur = ms.isEmpty ? null : ms.first;
    final prev = ms.length < 2 ? null : ms[1];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (cur != null)
        Wrap(spacing: 8, runSpacing: 8, children: [
          StatCard(
              label: 'دخل ${kMonthsAr[DateTime.parse('${cur['month']}').month - 1]}',
              value: money(cur['total_income']),
              icon: Icons.trending_up,
              color: kSuccessDeep,
              tip: kPlatformIncomeDesc),
          if (prev != null)
            StatCard(
                label: 'دخل ${kMonthsAr[DateTime.parse('${prev['month']}').month - 1]}',
                value: money(prev['total_income']),
                icon: Icons.trending_flat,
                tip: kPrevMonthNote),
          StatCard(
              label: kReportDeliveredOrders,
              value: '${cur['delivered_orders']}',
              icon: Icons.receipt_long_outlined,
              tip: kReportDeliveredOrdersDesc),
        ]),
      const SizedBox(height: 8),
      for (final m in ms)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(
                        '${kMonthsAr[DateTime.parse('${m['month']}').month - 1]} ${DateTime.parse('${m['month']}').year}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                Text(money(m['total_income']),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16, color: kSuccessDeep)),
              ]),
              const Divider(height: 14),
              _row(kCommissions, money(m['commission'])),
              _row(kLedgerSubscriptionFeeB, money(m['subscription_fees'])),
              _row(kLedgerDeliveryFee, money(m['delivery_fees'])),
              _row(kNavCustomerFees, money(m['customer_fees'])),
              // أجر المندوبين بيخصم من دخل المنصة، فبيتعرض بالسالب عشان نزول الرقم يبان سببه.
              _row('سالب أجر المندوبين', '-${money(numOf(m['courier_payout']))}',
                  color: Colors.red.shade700),
              _row('الصافي', money(m['total_income']), color: kSuccessDeep),
              _row(kGatewayFeesCollected, money(m['payment_fees']), color: Colors.black54),
              _row(kTaxCollected, money(m['tax_collected']), color: Colors.black54),
              _row(kReportDeliveredOrders, '${m['delivered_orders']}', color: Colors.black54),
            ]),
          ),
        ),
    ]);
  }
}
