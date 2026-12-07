import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';
import 'billing_statement.dart';

/// شاشة التقارير المالية: ملخص الشهر على مستوى المنصة (طلبات، عمولة، رسوم توصيل سحابة، مستحق للشركاء)
/// + جدول المتاجر باتجاه واضح (ليك/عليك) وفلترة، والضغطة على متجر بتفتح كشف حسابه التفصيلي.
/// الداتا من GET admin/billing?month=YYYY-MM (الدالة private.finance_overview، db/014).
class BillingPage extends StatefulWidget {
  /// embedded = بتتعرض جوه صفحة التقارير الواحدة (من غير هيدر مكرر).
  final bool embedded;
  const BillingPage({super.key, this.embedded = false});
  @override
  State<BillingPage> createState() => _BillingPageState();
}

const kMonthsAr = [kJanuary, kFebruary, kMarch, kApril, kMay, kJune, kJuly, kAugust, kSeptember, kOctober, kNovember, kDecember];

class _BillingPageState extends State<BillingPage> {
  Future<Map<String, dynamic>>? _f;
  late DateTime _month = () { final n = DateTime.now(); return DateTime(n.year, n.month, 1); }();
  String _filter = 'all'; // all | due_to_us | due_to_them | partners

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = _fetch());

  Future<Map<String, dynamic>> _fetch() async {
    Api.i.clearCache();
    final m = '${_month.year}-${'${_month.month}'.padLeft(2, '0')}-01';
    return await Api.i.get('billing', query: {'month': m}) as Map<String, dynamic>;
  }

  bool get _isCurrentMonth {
    final n = DateTime.now();
    return _month.year == n.year && _month.month == n.month;
  }

  void _shift(int d) => setState(() {
        _month = DateTime(_month.year, _month.month + d, 1);
        _load();
      });

  Future<void> _open(Map<String, dynamic> r) async {
    await showDialog<void>(context: context, builder: (_) => BillingStatement(r));
    _load();
  }

  /// اتجاه الرصيد من ناحيتك: موجب = المتجر مدين لك (ليك)، سالب = انت مدين للمتجر (عليك).
  Widget _direction(num bal) {
    final String t;
    final Color c;
    final num v;
    if (bal > 0) {
      t = kOwedToYou;
      c = Colors.red.shade700;
      v = bal;
    } else if (bal < 0) {
      t = kOwedByYou;
      c = kBrand;
      v = -bal;
    } else {
      t = kSettledShort;
      c = Colors.black45;
      v = 0;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(10)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(t, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c)),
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
    if (numOf(r['month_delivery_fees']) > 0) parts.add('توصيل سحابة ${money(r['month_delivery_fees'])}');
    if (numOf(r['month_food_credit']) > 0) parts.add('أكل مجمع للمتجر ${money(r['month_food_credit'])}');
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (widget.embedded)
        Align(alignment: AlignmentDirectional.centerStart, child: IconButton(onPressed: _load, icon: const Icon(Icons.refresh), tooltip: kRefresh))
      else
        PageHeader(kMonthlyAccounts, actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh), tooltip: kRefresh)]),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_right), tooltip: kPrevMonth),
          Expanded(
              child: Center(
                  child: Text('${kMonthsAr[_month.month - 1]} ${_month.year}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)))),
          IconButton(
              onPressed: _isCurrentMonth ? null : () => _shift(1),
              icon: const Icon(Icons.chevron_left),
              tooltip: kNextMonth),
        ]),
      ),
      Expanded(
        child: Loader<Map<String, dynamic>>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            final t = (d['totals'] as Map).cast<String, dynamic>();
            var rs = (d['restaurants'] as List).cast<Map<String, dynamic>>();
            if (_filter == 'due_to_us') {
              rs = rs.where((r) => numOf(r['balance']) > 0).toList();
            } else if (_filter == 'due_to_them') {
              rs = rs.where((r) => numOf(r['balance']) < 0).toList();
            } else if (_filter == 'partners') {
              rs = rs.where((r) => r['is_partner'] == true).toList();
            }
            return ListView(padding: pagePad(context, top: 8), children: [
              DSection(kMonthSummary, Icons.insights_outlined, [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  StatCard(label: kDeliveredOrdersCount, value: '${t['delivered_orders'] ?? 0}', icon: Icons.receipt_long_outlined,
                      tip: kDeliveredOrdersMoneyTip),
                  StatCard(label: kOrdersCommission, value: money(t['commission']), icon: Icons.percent, color: Colors.red.shade700,
                      tip: kCommissionTip),
                  StatCard(label: kSahabaDelivery, value: money(t['delivery_fees']), icon: Icons.delivery_dining_outlined,
                      tip: kDeliveryFeesTip),
                  StatCard(label: kGatewayFeesLabel, value: money(t['payment_fees']), icon: Icons.credit_card_outlined, color: Colors.red.shade700,
                      tip: kGatewayFeesTip),
                  StatCard(label: kDueToStoresOnlinePartners, value: money(t['partner_food_credit']), icon: Icons.handshake_outlined, color: kBrand,
                      tip: kOnlineFoodCashTip),
                ]),
                if (numOf(t['subscription_fees']) > 0)
                  HelpText('ورسوم اشتراكات بقيمة ${money(t['subscription_fees'])} اتسجلت الشهر ده.'),
              ], hint: kBillingNumbersNote),
              DSection(kStoreAccounts, Icons.storefront_outlined, [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(spacing: 8, children: [
                    ChoiceChip(label: const Text(kAll), selected: _filter == 'all', onSelected: (_) => setState(() => _filter = 'all')),
                    ChoiceChip(label: const Text(kDueToYou), selected: _filter == 'due_to_us', onSelected: (_) => setState(() => _filter = 'due_to_us')),
                    ChoiceChip(label: const Text(kDueToStores), selected: _filter == 'due_to_them', onSelected: (_) => setState(() => _filter = 'due_to_them')),
                    ChoiceChip(label: const Text(kPartners), selected: _filter == 'partners', onSelected: (_) => setState(() => _filter = 'partners')),
                  ]),
                ),
                if (rs.isEmpty)
                  emptyState(_filter == 'all' ? kStoresEmpty : kStoresNoFilterResults)
                else
                  for (final r in rs)
                    Card(
                      child: ResTile(
                        onTap: () => _open(r),
                        leading: Icon(r['is_partner'] == true ? Icons.handshake_outlined : Icons.receipt_long_outlined, color: kBrand),
                        title: Text('#${r['short_no']} ${r['name']}${r['branch_name'] != null ? ' - ${r['branch_name']}' : ''}'),
                        subtitle: Text(_storeSubtitle(r)),
                        actions: [
                          _direction(numOf(r['balance'])),
                          const Icon(Icons.chevron_left, color: Colors.grey),
                        ],
                      ),
                    ),
              ], hint: kStoreBalancesTip),
            ]);
          },
        ),
      ),
    ]);
  }
}




