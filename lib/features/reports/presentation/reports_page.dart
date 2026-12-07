import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../billing/presentation/billing_page.dart' show BillingPage, kMonthsAr;
import '../../payments/presentation/payments_page.dart';
import '../../../core/theme/app_colors.dart';
import '../state/reports_cubit.dart';

/// مدخل التقارير الواحد (٢ ديسمبر، بطلب أحمد بعد ما حس إنه تايه فيهم):
/// صفحة هبوط فيها بحث + التقارير متجمعة في ٤ مواضيع (المبيعات / الفلوس / التشغيل / التسويق)،
/// وكل تقرير كارت بيقول بيجاوب على إيه. فتح تقرير بيعرضه جوه نفس الصفحة مع زرار رجوع.
/// التقارير نفسها قراءة بس من private.report_* (db/022) + finance_overview المدققة.
/// الصفحة بترسم ReportsState بس، وكل الاختيارات والجلب فى ReportsCubit.
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ReportsCubit()..loadRestaurants(),
        child: const _ReportsView(),
      );
}

class _Report {
  final String key, title, desc, group;
  final IconData icon;
  final String hint;
  const _Report(this.key, this.title, this.desc, this.group, this.icon, this.hint);
}

const _groups = [
  (kReportGroupSales, Icons.shopping_bag_outlined),
  (kReportGroupMoney, Icons.account_balance_wallet_outlined),
  (kNavGroupOps, Icons.bolt_outlined),
  (kReportGroupMarketing, Icons.local_offer_outlined),
];

const _reports = [
  _Report('items', kItemSales, kReportItemsSoldDesc, kReportGroupSales, Icons.lunch_dining_outlined,
      kItemSalesDesc),
  _Report('peak', kReportPeakHours, kReportOrdersDistributionDesc, kReportGroupSales, Icons.schedule_outlined,
      kReportOrdersDistributionNote),
  _Report('platform', kPlatformIncome, kIncomeBreakdownDescShort, kReportGroupMoney, Icons.trending_up,
      kIncomeBreakdownDesc),
  _Report('billing', kMonthlyAccounts, kReportStoreBalancesDesc, kReportGroupMoney, Icons.receipt_long_outlined, ''),
  _Report('payments', kPaymentsLog, kOnlinePaymentsDesc, kReportGroupMoney, Icons.payments_outlined, ''),
  _Report('cancellations', kReportCancellations, kCancelRateDescShort, kNavGroupOps, Icons.cancel_outlined,
      kCancelRateDesc),
  _Report('idle', kInactiveStores, kIdleStoresDescShort, kNavGroupOps, Icons.snooze_outlined,
      kIdleStoresDesc),
  _Report('coupons', kNavCoupons, kReportCouponsCardDesc, kReportGroupMarketing, Icons.confirmation_number_outlined,
      kReportCouponsUsageDesc),
];

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  // ---------- صفحة الهبوط ----------

  Widget _landing(BuildContext context, ReportsState s, ReportsCubit c) {
    final q = s.q.trim();
    bool match(_Report r) => q.isEmpty || r.title.contains(q) || r.desc.contains(q) || r.group.contains(q);
    return ListView(padding: pagePad(context, top: 0), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
        child: TextField(
          onChanged: c.setQuery,
          decoration: InputDecoration(
            hintText: kReportSearchHint,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
          ),
        ),
      ),
      for (final g in _groups)
        if (_reports.any((r) => r.group == g.$1 && match(r)))
          DSection(g.$1, g.$2, [
            for (final r in _reports.where((r) => r.group == g.$1 && match(r)))
              Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: kBrand.withValues(alpha: 0.1), child: Icon(r.icon, color: kBrand, size: 20)),
                  title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(r.desc, style: const TextStyle(fontSize: 12.5)),
                  trailing: const Icon(Icons.chevron_left, color: Colors.black38),
                  onTap: () => c.openReport(r.key),
                ),
              ),
          ]),
      if (q.isNotEmpty && !_reports.any(match)) emptyState(kNoReportFound),
    ]);
  }

  // ---------- شكل التقرير المفتوح ----------

  Widget _openView(BuildContext context, ReportsState s, ReportsCubit c) {
    final r = _reports.firstWhere((x) => x.key == s.open);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(r.title, actions: [
        if (s.hasStore)
          RestaurantPicker(restaurants: s.restaurants, value: s.rid, onChanged: c.setRid),
        if (s.isApiReport)
          IconButton(onPressed: c.refresh, icon: const Icon(Icons.refresh), tooltip: kRefresh),
        TextButton.icon(
          onPressed: c.closeReport,
          icon: const Icon(Icons.arrow_forward, size: 18),
          label: const Text(kAllReports),
        ),
      ]),
      if (s.hasMonth)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: _monthNav(s, c)),
      if (s.open == 'idle')
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 8, children: [
            for (final d in [7, 14, 30])
              ChoiceChip(label: Text('آخر $d يوم'), selected: s.days == d, onSelected: (_) => c.setDays(d)),
          ]),
        ),
      Expanded(
        child: s.open == 'billing'
            ? const BillingPage(embedded: true)
            : s.open == 'payments'
                ? const PaymentsPage(embedded: true)
                : Loader<Map<String, dynamic>>(
                    future: s.future,
                    onRetry: c.load,
                    builder: (d) => ListView(padding: pagePad(context, top: 8), children: [
                      DSection(r.title, r.icon, [
                        if (s.open == 'items') ..._itemsReport(d),
                        if (s.open == 'platform') ..._platformReport(d),
                        if (s.open == 'cancellations') ..._cancelReport(d),
                        if (s.open == 'peak') ..._peakReport(d),
                        if (s.open == 'coupons') ..._couponReport(d),
                        if (s.open == 'idle') ..._idleReport(d, s.days),
                      ], hint: r.hint.isEmpty ? null : r.hint),
                    ]),
                  ),
      ),
    ]);
  }

  Widget _monthNav(ReportsState s, ReportsCubit c) => Row(children: [
        IconButton(onPressed: () => c.shiftMonth(-1), icon: const Icon(Icons.chevron_right), tooltip: kPrevMonth),
        Expanded(child: Center(child: Text('${kMonthsAr[s.month.month - 1]} ${s.month.year}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)))),
        IconButton(onPressed: s.isCurrentMonth ? null : () => c.shiftMonth(1), icon: const Icon(Icons.chevron_left), tooltip: kNextMonth),
      ]);

  Widget _row(String title, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ]),
      );

  Widget _bar(String label, int n, int max, {double width = 200}) {
    final h = max == 0 ? 0.0 : (n / max);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        Text('$n', style: const TextStyle(fontSize: 10, color: Colors.black54)),
        const SizedBox(height: 3),
        Container(
          width: width < 60 ? width : 26,
          height: 4 + 90 * h,
          decoration: BoxDecoration(color: n == max && max > 0 ? kWarn : kBrand.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontSize: 10.5, color: Colors.black54)),
      ]),
    );
  }

  // ---------- التقارير ----------

  List<Widget> _itemsReport(Map<String, dynamic> d) {
    final items = (d['items'] as List).cast<Map<String, dynamic>>();
    final totalRev = items.fold<num>(0, (a, i) => a + numOf(i['revenue']));
    final totalQty = items.fold<num>(0, (a, i) => a + numOf(i['qty']));
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: kReportItemsSold, value: '${items.length}', icon: Icons.lunch_dining_outlined, tip: kReportDistinctItemsDesc),
        StatCard(label: kReportTotalPieces, value: '$totalQty', icon: Icons.inventory_2_outlined, tip: kTotalQtyDesc),
        StatCard(label: kReportItemsRevenue, value: money(totalRev), icon: Icons.payments_outlined, color: kSuccessDeep, tip: kItemsRevenueDesc),
      ]),
      const SizedBox(height: 8),
      if (items.isEmpty) emptyState(kNoDeliveredSales),
      if (items.isNotEmpty) const Padding(padding: EdgeInsets.only(bottom: 6, right: 4), child: Text(kSortedByRevenueDesc, style: TextStyle(fontSize: 12, color: Colors.black54))),
      for (var i = 0; i < items.length; i++)
        Card(
          child: ListTile(
            dense: true,
            leading: CircleAvatar(radius: 13, backgroundColor: i == 0 ? kWarn.withValues(alpha: 0.15) : kBrand.withValues(alpha: 0.08), child: Text('${i + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: i == 0 ? kWarn : kBrand))),
            title: Text(items[i]['variant'] == null || '${items[i]['variant']}'.isEmpty ? '${items[i]['name']}' : '${items[i]['name']} (${items[i]['variant']})'),
            subtitle: Text('${items[i]['qty']} قطعة في ${items[i]['orders']} طلب'),
            trailing: Text(money(items[i]['revenue']), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
    ];
  }

  List<Widget> _platformReport(Map<String, dynamic> d) {
    final months = (d['months'] as List).cast<Map<String, dynamic>>().reversed.toList();
    final cur = months.isEmpty ? null : months.first;
    final prev = months.length < 2 ? null : months[1];
    return [
      if (cur != null)
        Wrap(spacing: 8, runSpacing: 8, children: [
          StatCard(label: 'دخل ${kMonthsAr[DateTime.parse('${cur['month']}').month - 1]}', value: money(cur['total_income']), icon: Icons.trending_up, color: kSuccessDeep, tip: kPlatformIncomeDesc),
          if (prev != null)
            StatCard(label: 'دخل ${kMonthsAr[DateTime.parse('${prev['month']}').month - 1]}', value: money(prev['total_income']), icon: Icons.trending_flat, tip: kPrevMonthNote),
          StatCard(label: kReportDeliveredOrders, value: '${cur['delivered_orders']}', icon: Icons.receipt_long_outlined, tip: kReportDeliveredOrdersDesc),
        ]),
      const SizedBox(height: 8),
      for (final m in months)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('${kMonthsAr[DateTime.parse('${m['month']}').month - 1]} ${DateTime.parse('${m['month']}').year}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                Text(money(m['total_income']), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kSuccessDeep)),
              ]),
              const Divider(height: 14),
              _row(kCommissions, money(m['commission'])),
              _row(kLedgerSubscriptionFeeB, money(m['subscription_fees'])),
              _row(kLedgerDeliveryFee, money(m['delivery_fees'])),
              _row(kNavCustomerFees, money(m['customer_fees'])),
              // أجر المندوبين بيخصم من دخل المنصة، فبيتعرض بالسالب عشان نزول الرقم يبان سببه.
              _row('سالب أجر المندوبين', '-${money(numOf(m['courier_payout']))}', color: Colors.red.shade700),
              _row('الصافي', money(m['total_income']), color: kSuccessDeep),
              _row(kGatewayFeesCollected, money(m['payment_fees']), color: Colors.black54),
              _row(kTaxCollected, money(m['tax_collected']), color: Colors.black54),
              _row(kReportDeliveredOrders, '${m['delivered_orders']}', color: Colors.black54),
            ]),
          ),
        ),
    ];
  }

  List<Widget> _cancelReport(Map<String, dynamic> d) {
    final rs = (d['restaurants'] as List).cast<Map<String, dynamic>>();
    final totalO = rs.fold<num>(0, (a, r) => a + numOf(r['total_orders']));
    final totalC = rs.fold<num>(0, (a, r) => a + numOf(r['cancelled']));
    final pct = totalO == 0 ? 0 : (totalC * 100 / totalO);
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: kReportMonthOrders, value: '$totalO', icon: Icons.receipt_long_outlined, tip: kAllMonthOrdersDesc),
        StatCard(label: kCancelledF, value: '$totalC', icon: Icons.cancel_outlined, color: Colors.red.shade700, tip: kReportCancellationsDesc),
        StatCard(label: kCancelRate, value: '${pct.toStringAsFixed(2)}%', icon: Icons.percent, color: totalC == 0 ? kSuccessDeep : Colors.red.shade700, tip: kCancellationRateDesc),
      ]),
      const SizedBox(height: 8),
      if (rs.isEmpty) emptyState(kNoOrdersThisMonth),
      for (final r in rs)
        Card(
          child: ListTile(
            dense: true,
            leading: Icon(Icons.storefront_outlined, color: kBrand),
            title: Text('#${r['short_no']} ${r['name']}'),
            subtitle: Text([
              '${r['cancelled']} من ${r['total_orders']} طلب',
              if ((r['reasons'] as Map).isNotEmpty)
                ...(r['reasons'] as Map).entries.map((e) => '${_reasonAr('${e.key}')}: ${e.value}'),
            ].join(' • ')),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: (numOf(r['cancelled']) == 0 ? kSuccessDeep : Colors.red.shade700).withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('${r['cancel_pct']}%', style: TextStyle(fontWeight: FontWeight.bold, color: numOf(r['cancelled']) == 0 ? kSuccessDeep : Colors.red.shade700)),
            ),
          ),
        ),
    ];
  }

  String _reasonAr(String r) => const {
        'payment_timeout': kPayTimeoutB,
        'customer': kCancelledByCustomer,
        'customer_cancelled': kCancelledByCustomer,
        'restaurant': kCancelledByStore,
        'restaurant_cancelled': kCancelledByStore,
        kNotSetB: kNoReasonRecorded,
      }[r] ?? r;

  List<Widget> _peakReport(Map<String, dynamic> d) {
    final hours = (d['by_hour'] as List).cast<Map<String, dynamic>>();
    final days = (d['by_weekday'] as List).cast<Map<String, dynamic>>();
    final maxH = hours.fold<int>(0, (a, h) => numOf(h['orders']).toInt() > a ? numOf(h['orders']).toInt() : a);
    final maxD = days.fold<int>(0, (a, x) => numOf(x['orders']).toInt() > a ? numOf(x['orders']).toInt() : a);
    const dowAr = [kSunday, kMonday, kTuesdayShort, kWednesdayShort, kThursday, kFriday, kSaturday];
    return [
      DSection(kReportOrdersByHour, Icons.schedule_outlined, [
        SizedBox(
          height: 130,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (final h in hours) _bar('${h['hour']}', numOf(h['orders']).toInt(), maxH),
              ]),
            ),
          ),
        ),
      ], hint: kReportByHourDesc),
      DSection(kReportOrdersByWeekday, Icons.calendar_view_week_outlined, [
        SizedBox(
          height: 130,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (final x in days) _bar(dowAr[numOf(x['dow']).toInt()], numOf(x['orders']).toInt(), maxD, width: 40),
          ]),
        ),
      ], hint: kReportByWeekdayDesc),
    ];
  }

  List<Widget> _couponReport(Map<String, dynamic> d) {
    final cs = (d['coupons'] as List).cast<Map<String, dynamic>>();
    final totalDisc = cs.fold<num>(0, (a, c) => a + numOf(c['month_discount']));
    final totalUses = cs.fold<num>(0, (a, c) => a + numOf(c['month_uses']));
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: kReportMonthUses, value: '$totalUses', icon: Icons.confirmation_number_outlined, tip: kReportCouponOrdersDesc),
        StatCard(label: kReportCouponsCost, value: money(totalDisc), icon: Icons.sell_outlined, color: Colors.red.shade700, tip: kReportCouponsCostDesc),
      ]),
      const SizedBox(height: 8),
      if (cs.isEmpty) emptyState(kNoCouponsUsed),
      for (final c in cs)
        Card(
          child: ListTile(
            dense: true,
            leading: Icon(Icons.confirmation_number_outlined, color: kBrand),
            title: Text('${c['code']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${c['restaurant_name'] ?? kAllStores} • ${c['month_uses']} استخدام الشهر ده • ${c['lifetime_uses']} من أوله'),
            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(money(c['month_discount']), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade700)),
              Text('طلبات بـ ${money(c['month_orders_total'])}', style: const TextStyle(fontSize: 11, color: Colors.black45)),
            ]),
          ),
        ),
    ];
  }

  List<Widget> _idleReport(Map<String, dynamic> d, int days) {
    final ss = (d['stores'] as List).cast<Map<String, dynamic>>();
    final never = ss.where((s) => s['last_order_at'] == null).length;
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        StatCard(label: kIdleStores, value: '${ss.length}', icon: Icons.snooze_outlined, color: kWarn, tip: 'متاجر شغالة مفيهاش أي طلب (غير ملغي) من \$days يوم أو أكتر.'),
        StatCard(label: kNoOrdersAtAll, value: '$never', icon: Icons.new_releases_outlined, color: Colors.red.shade700, tip: kNeverDeliveredDesc),
      ]),
      const SizedBox(height: 8),
      if (ss.isEmpty) emptyState(kNoIdleStores),
      for (final s in ss)
        Card(
          child: ListTile(
            dense: true,
            leading: Icon(Icons.storefront_outlined, color: s['last_order_at'] == null ? Colors.red.shade700 : kWarn),
            title: Text('#${s['short_no']} ${s['name']}${s['branch_name'] != null ? ' - ${s['branch_name']}' : ''}'),
            subtitle: Text(s['last_order_at'] == null
                ? kNeverDelivered
                : 'آخر طلب ${dt(s['last_order_at'])} • من ${s['idle_day_count']} يوم'),
            trailing: s['subscription_ends_at'] == null
                ? null
                : Text('اشتراكه ينتهي ${dOnly(s['subscription_ends_at'])}', style: const TextStyle(fontSize: 11, color: Colors.black45)),
          ),
        ),
    ];
  }


  @override
  Widget build(BuildContext context) => BlocBuilder<ReportsCubit, ReportsState>(
        builder: (context, s) {
          final c = context.read<ReportsCubit>();
          if (s.open != null) return PullToRefresh(onRefresh: c.reload, child: _openView(context, s, c));
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const PageHeader(kNavReports),
            Expanded(child: _landing(context, s, c)),
          ]);
        },
      );
}
