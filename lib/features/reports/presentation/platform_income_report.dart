import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../billing/presentation/billing_page.dart' show kMonthsAr;

/// تقرير «دخل المنصة»: كروت الشهر الحالى واللى قبله، وتحته كل شهر بسطوره
/// عشان لو الرقم نزل يبان سببه. قراءة بس، والبيانات جاية جاهزة من
/// private.report_platform_income.
///
/// معنى الحقول من نسخة الدالة الحالية:
/// - total_income = العمولة + رسوم الاشتراكات + رسوم العملاء (دخل المنصة الصافي،
///   وبيتقري من السيرفر زى ما هو — الواجهة مابتحسبهوش).
/// - رسوم التوصيل فلوس محصّلة بتتقال للمندوب، مش دخل: بتتعرض في كارت لوحدها تحت
///   كارت الشهر، وأجر المندوبين في كارت تاني منفصل. ممنوع أي «فرق» أو «صافي» بينهم
///   (قرار أحمد 2026-12-06): التوصيل تلات تسعيرات مستقلة ومفيش مقارنة بينهم في أي شاشة.
///
/// اتفصل من reports_page.dart عشان يبقى قابل للعرض لوحده فى تست السكرين شوت.
class PlatformIncomeReport extends StatelessWidget {
  const PlatformIncomeReport({super.key, required this.months});

  /// الشهور كما هى من الـapi، أى ترتيب — بنرتبها الأحدث الأول هنا.
  final List<Map<String, dynamic>> months;

  Widget _row(String title, String value, {Color? color, bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            Text(
              value,              style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ms = [...months]
      ..sort((a, b) => '${b['month']}'.compareTo('${a['month']}'));
    final cur = ms.isEmpty ? null : ms.first;
    final prev = ms.length < 2 ? null : ms[1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (cur != null)
          ResponsiveGrid(minItemWidth: 240, maxColumns: 4, children: [
              StatCard(
                label:
                    'دخل ${kMonthsAr[DateTime.parse('${cur['month']}').month - 1]}',
                value: money(cur['total_income']),
                icon: Icons.trending_up,
                color: kSuccessDeep,
                tip: kPlatformIncomeDesc,
              ),
              if (prev != null)
                StatCard(
                  label:
                      'دخل ${kMonthsAr[DateTime.parse('${prev['month']}').month - 1]}',
                  value: money(prev['total_income']),
                  icon: Icons.trending_flat,
                  tip: kPrevMonthNote,
                ),
              StatCard(
                label: kReportDeliveredOrders,
                value: '${cur['delivered_orders']}',
                icon: Icons.receipt_long_outlined,
                tip: kReportDeliveredOrdersDesc,
              ),
            ],          ),
        const SizedBox(height: 8),
        for (final m in ms)
          // على الديسكتوب الكارت كان بيفرد الليبل يمين والرقم شمال وبينهم مسافة كبيرة
          // فالعين مش بتربطهم. بنحد عرض بلوك الشهر بـ720 (الموبايل والتابلت أوسع من كده
          // أصلاً فمفيش تغيير عندهم).
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${kMonthsAr[DateTime.parse('${m['month']}').month - 1]} ${DateTime.parse('${m['month']}').year}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Text(
                                money(m['total_income']),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: kSuccessDeep,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 14),
                          // دخل المنصة: التلاتة دول بس هما اللى بيدخلوا فى total_income.
                          _row(kCommissions, money(m['commission'])),
                          _row(
                            kLedgerSubscriptionFeeB,
                            money(m['subscription_fees']),
                          ),
                          _row(kNavCustomerFees, money(m['customer_fees'])),
                          // الصافى جاي من السيرفر زى ما هو، مش مجموع فى الواجهة.
                          _row(
                            'إجمالي دخل سحابة',
                            money(m['total_income']),
                            color: kSuccessDeep,
                            bold: true,
                          ),
                          const Divider(height: 18),
                          _row(
                            kGatewayFeesCollected,
                            money(m['payment_fees']),
                            color: Colors.black54,
                          ),
                          _row(
                            kTaxCollected,
                            money(m['tax_collected']),
                            color: Colors.black54,
                          ),
                          _row(
                            kReportDeliveredOrders,
                            '${m['delivered_orders']}',
                            color: Colors.black54,
                          ),
                          const Divider(height: 18),
                          // استردادات الشهر بمصدرها: اللي اتحمّله المتجر واللي اتحمّلته سحابة.
                          _row(
                            'استردادات (إجمالي)',
                            money(m['refunds_total']),
                            color: Colors.black54,
                          ),
                          _row(
                            'منها على المتاجر',
                            money(m['refunds_store']),
                            color: Colors.black54,
                          ),
                          _row(
                            'منها على سحابة',
                            money(m['refunds_sahaba']),
                            color: Colors.black54,
                          ),
                          const Divider(height: 18),
                          // أجر رحلات الإلغاء: مين اتحمّله — من غير أي سطر «صافي».
                          _row(
                            'رحلات إلغاء (إجمالي)',
                            money(m['cancel_trips_total']),
                            color: Colors.black54,
                          ),
                          _row(
                            'على المتجر',
                            money(m['cancel_trips_store']),
                            color: Colors.black54,
                          ),
                          _row(
                            'على العميل',
                            money(m['cancel_trips_customer']),
                            color: Colors.black54,
                          ),
                          _row(
                            'على سحابة',
                            money(m['cancel_trips_sahaba']),
                            color: Colors.black54,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // رقمين التوصيل في كارتين منفصلين (قرار ٧ ديسمبر): رقمين في كارت
                  // واحد العين بتقراهم كهامش، والاتنين تسعيرين مستقلين مفيش بينهم
                  // أي فرق أو مقارنة.
                  const SizedBox(height: AppSpacing.sm),
                  ResponsiveGrid(minItemWidth: 240, maxColumns: 2, children: [
                    StatCard(
                      label: 'رسوم التوصيل (المحصّل)',
                      value: money(m['delivery_fees']),
                      icon: Icons.local_shipping_outlined,
                      color: Colors.black54,
                      tip: kDeliveryFeesCollectedTip,
                    ),
                    StatCard(
                      label: 'أجر المندوبين (تكلفة)',
                      value: money(numOf(m['courier_payout'])),
                      icon: Icons.payments_outlined,
                      color: Colors.red.shade700,
                      tip: kCourierPayCostTip,
                    ),
                  ]),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
