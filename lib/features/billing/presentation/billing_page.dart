import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';
import '../domain/billing_repo.dart';
import '../state/billing_cubit.dart';
import 'billing_statement.dart';

/// شاشة التقارير المالية: ملخص الشهر على مستوى المنصة (طلبات، عمولة، رسوم توصيل سحابة، مستحق للشركاء)
/// + جدول المتاجر باتجاه واضح (ليك/عليك) وفلترة، والضغطة على متجر بتفتح كشف حسابه التفصيلي.
/// الداتا من GET admin/billing?month=YYYY-MM (الدالة private.finance_overview، db/014).
/// الويدجت بيرسم BillingState بس، والنداءات كلها فى BillingCubit.
class BillingPage extends StatelessWidget {
  /// embedded = بتتعرض جوه صفحة التقارير الواحدة (من غير هيدر مكرر).
  final bool embedded;

  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final BillingRepo? repo;
  const BillingPage({super.key, this.embedded = false, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => BillingCubit(repo: repo),
        child: _BillingView(embedded: embedded),
      );
}

const kMonthsAr = [kJanuary, kFebruary, kMarch, kApril, kMay, kJune, kJuly, kAugust, kSeptember, kOctober, kNovember, kDecember];

/// اتجاه الرصيد من ناحيتك: موجب = المتجر مدين لك (ليك)، سالب = انت مدين للمتجر (عليك).
Widget _direction(num bal) {
  final String t;
  final Color c;
  final num v;
  if (bal > 0) {
    t = kOwedToYou;
    c = kDanger;
    v = bal;
  } else if (bal < 0) {
    t = kOwedByYou;
    c = kBrand;
    v = -bal;
  } else {
    t = kSettledShort;
    c = kInkMuted;
    v = 0;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    decoration: BoxDecoration(color: c.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
      Text(t, style: TextStyle(fontSize: AppText.sizeXxs, fontWeight: FontWeight.w700, color: c)),
      Text(money(v), style: TextStyle(fontWeight: FontWeight.bold, color: c)),
    ]),
  );
}

String _storeSubtitle(Map<String, dynamic> r) {
  final parts = <String>[
    '${r['plan_name'] ?? kWithoutSubscription}',
    '${r['delivered_orders'] ?? 0} طلب الشهر ده',
  ];
  if (numOf(r['month_commission']) > 0) parts.add('عمولة ${money(r['month_commission'])}');
  if (numOf(r['month_delivery_fees']) > 0) parts.add('رسوم التوصيل ${money(r['month_delivery_fees'])}');
  if (numOf(r['month_food_credit']) > 0) parts.add('أكل مجمع للمتجر ${money(r['month_food_credit'])}');
  return parts.join(' • ');
}

class _BillingView extends StatelessWidget {
  final bool embedded;
  const _BillingView({required this.embedded});

  Future<void> _open(BuildContext context, Map<String, dynamic> r) async {
    await showDialog<void>(context: context, builder: (_) => BillingStatement(r));
    if (context.mounted) context.read<BillingCubit>().reload();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<BillingCubit, BillingState>(
        builder: (context, s) {
          final c = context.read<BillingCubit>();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (embedded)
              Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(onPressed: c.reload, icon: const Icon(Icons.refresh), tooltip: kRefresh))
            else
              PageHeader(kMonthlyAccounts,
                  actions: [IconButton(onPressed: c.reload, icon: const Icon(Icons.refresh), tooltip: kRefresh)]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(children: [
                IconButton(onPressed: () => c.shift(-1), icon: const Icon(Icons.chevron_right), tooltip: kPrevMonth),
                Expanded(
                    child: Center(
                        child: Text('${kMonthsAr[s.month.month - 1]} ${s.month.year}',
                            style: const TextStyle(fontSize: AppText.sizeLg, fontWeight: FontWeight.w800)))),
                IconButton(
                    onPressed: s.isCurrentMonth ? null : () => c.shift(1),
                    icon: const Icon(Icons.chevron_left),
                    tooltip: kNextMonth),
              ]),
            ),
            Expanded(
              child: Loader<Map<String, dynamic>>(
                future: s.future,
                onRetry: c.reload,
                builder: (d) {
                  final t = (d['totals'] as Map).cast<String, dynamic>();
                  var rs = (d['restaurants'] as List).cast<Map<String, dynamic>>();
                  if (s.filter == 'due_to_us') {
                    rs = rs.where((r) => numOf(r['balance']) > 0).toList();
                  } else if (s.filter == 'due_to_them') {
                    rs = rs.where((r) => numOf(r['balance']) < 0).toList();
                  } else if (s.filter == 'partners') {
                    rs = rs.where((r) => r['is_partner'] == true).toList();
                  }
                  return ListView(padding: pagePad(context, top: 8), children: [
                    DSection(kMonthSummary, Icons.insights_outlined, [
                      ResponsiveGrid(minItemWidth: 240, maxColumns: 4, children: [
                        StatCard(
                            label: kDeliveredOrdersCount,
                            value: '${t['delivered_orders'] ?? 0}',
                            icon: Icons.receipt_long_outlined,
                            tip: kDeliveredOrdersMoneyTip),
                        StatCard(
                            label: kOrdersCommission,
                            value: money(t['commission']),
                            icon: Icons.percent,
                            color: kDanger,
                            tip: kCommissionTip),
                        StatCard(
                            label: kDeliveryFeesCollected,
                            value: money(t['delivery_fees']),
                            icon: Icons.delivery_dining_outlined,
                            tip: kDeliveryFeesCollectedTip),
                        StatCard(
                            label: kGatewayFeesLabel,
                            value: money(t['payment_fees']),
                            icon: Icons.credit_card_outlined,
                            color: kDanger,
                            tip: kGatewayFeesTip),
                        StatCard(
                            label: kDueToStoresOnlinePartners,
                            value: money(t['partner_food_credit']),
                            icon: Icons.handshake_outlined,
                            color: kBrand,
                            tip: kOnlineFoodCashTip),
                      ]),
                      if (numOf(t['subscription_fees']) > 0)
                        HelpText('ورسوم اشتراكات بقيمة ${money(t['subscription_fees'])} اتسجلت الشهر ده.'),
                      // finance_overview بيستثني المتاجر التجريبية من الأرقام؛ من غير السطر ده الرقم بيبان
                      // ناقص من غير سبب (قرار 2026-12-07).
                      if (numOf(d['excluded_test_restaurants']) > 0)
                        Tooltip(
                          message: kExcludedTestStoresTip,
                          child: HelpText(
                              '$kExcludedTestStores ${numOf(d['excluded_test_restaurants']).toInt()} $kExcludedTestStoresNote'),
                        ),
                    ], hint: kBillingNumbersNote),
                    DSection(kStoreAccounts, Icons.storefront_outlined, [
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Wrap(spacing: 8, children: [
                          ChoiceChip(
                              label: const Text(kAll),
                              selected: s.filter == 'all',
                              onSelected: (_) => c.setFilter('all')),
                          ChoiceChip(
                              label: const Text(kDueToYou),
                              selected: s.filter == 'due_to_us',
                              onSelected: (_) => c.setFilter('due_to_us')),
                          ChoiceChip(
                              label: const Text(kDueToStores),
                              selected: s.filter == 'due_to_them',
                              onSelected: (_) => c.setFilter('due_to_them')),
                          ChoiceChip(
                              label: const Text(kPartners),
                              selected: s.filter == 'partners',
                              onSelected: (_) => c.setFilter('partners')),
                        ]),
                      ),
                      if (rs.isEmpty)
                        emptyState(s.filter == 'all' ? kStoresEmpty : kStoresNoFilterResults)
                      else
                        for (final r in rs)
                          Card(
                            child: ResTile(
                              onTap: () => _open(context, r),
                              leading: Icon(r['is_partner'] == true ? Icons.handshake_outlined : Icons.receipt_long_outlined,
                                  color: kBrand),
                              title: Text(
                                  '#${r['short_no']} ${r['name']}${r['branch_name'] != null ? ' - ${r['branch_name']}' : ''}'),
                              subtitle: Text(_storeSubtitle(r)),
                              actions: [
                                _direction(numOf(r['balance'])),
                                const Icon(Icons.chevron_left, color: kInkMuted),
                              ],
                            ),
                          ),
                    ], hint: kStoreBalancesTip),
                  ]);
                },
              ),
            ),
          ]);
        },
      );
}
