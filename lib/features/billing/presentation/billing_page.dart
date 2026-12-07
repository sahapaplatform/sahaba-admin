import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';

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
    await showDialog<void>(context: context, builder: (_) => _Statement(r));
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

class _Statement extends StatefulWidget {
  final Map<String, dynamic> r;
  const _Statement(this.r);
  @override
  State<_Statement> createState() => _StatementState();
}

class _StatementState extends State<_Statement> {
  Future<Map<String, dynamic>>? _f;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() {
        Api.i.clearCache();
        _f = Api.i.get('billing', query: {'restaurant_id': '${widget.r['restaurant_id']}'}).then((v) => v as Map<String, dynamic>);
      });

  Future<void> _entry(bool settle, num balance) async {
    final amount = TextEditingController(text: settle && balance != 0 ? '${balance.abs().toStringAsFixed(2)}' : '');
    final note = TextEditingController();
    final ok = await showDialogChecked(
      () {
        final a = num.tryParse(amount.text.trim());
        if (a == null || a == 0) return kAmountInvalid;
        if (settle && a < 0) return kSettlementAmountInvalid;
        if (!settle && note.text.trim().isEmpty) return kManualAdjustmentReasonRequired;
        return null;
      },
      context: context,
      builder: (c) => AlertDialog(
        title: Text(settle ? (balance < 0 ? kRecordStorePayout : kRecordSettlementReceive) : kManualAdjustmentTitle),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              HelpText(settle
                  ? (balance < 0 ? kStorePayoutLogTip : kCashReceivedLogTip)
                  : kManualAdjustmentTip),
              TextField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(labelText: settle ? (balance < 0 ? kTransferredAmount : kReceivedAmount) : kAmountSigned, border: const OutlineInputBorder())),
              HelpText(settle ? kSettlementAmountTip : kAmountSignExample),
              const SizedBox(height: 8),
              TextField(controller: note, decoration: InputDecoration(labelText: settle ? kNoteOptional : kReasonRequiredBilling, border: const OutlineInputBorder())),
              HelpText(settle ? kSettlementNoteExample : kAdjustmentNoteTip),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text(kAuditActionCancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text(kLog)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.i.post(settle ? 'billing/settle' : 'billing/adjust', {
        'restaurant_id': widget.r['restaurant_id'],
        'amount': num.parse(amount.text.trim()),
        'note': note.text.trim(),
      });
      if (mounted) toast(context, kRecorded);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('كشف حساب ${widget.r['name']}'),
      content: SizedBox(
        width: 560,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _f,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
            if (s.hasError) return Text(errText(s.error!));
            final d = s.data!;
            final sub = d['subscription'] as Map<String, dynamic>?;
            final totals = (d['month_totals'] as Map).cast<String, dynamic>();
            final entries = (d['entries'] as List).cast<Map<String, dynamic>>();
            return SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  numOf(d['balance']) < 0 ? 'المستحق للمتجر عند سحابة: ${money(-numOf(d['balance']))}' : 'المستحق على المتجر: ${money(d['balance'])}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: numOf(d['balance']) < 0 ? kBrand : null)),
                HelpText(numOf(d['balance']) < 0
                    ? kSahabaPaysStoreTip
                    : kStoreBalanceTotalTip),
                Wrap(spacing: 8, children: [
                  FilledButton.icon(onPressed: () => _entry(true, numOf(d['balance'])), icon: const Icon(Icons.payments_outlined), label: const Text(kRecordSettlement)),
                  OutlinedButton.icon(onPressed: () => _entry(false, 0), icon: const Icon(Icons.tune), label: const Text(kManualAdjustment)),
                ]),
                const SectionTitle(kCurrentSubscription, kSubscriptionTermsTip),
                if (sub == null)
                  const Text(kOverviewNoSubscription)
                else ...[
                  Text('${sub['plan_name']} • ${kBillingTypes[sub['billing_type']] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(planTerms({...sub, 'monthly_price_snapshot': sub['monthly_price']}), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text('من ${dOnly(sub['starts_at'])} إلى ${dOnly(sub['ends_at'])}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  if (sub['monthly_order_cap'] != null)
                    Text('الطلبات المستخدمة من السقف: ${sub['orders_used']} / ${sub['monthly_order_cap']}', style: const TextStyle(fontSize: 12)),
                ],
                SectionTitle('الشهر ده (${'${d['month']}'.substring(0, 7)})', 'طلبات اتسلّمت: ${d['delivered_orders']} • مبيعات الأكل بعد الخصم: ${money(d['delivered_food_total'])}'),
                if (numOf(d['restaurant_discount_total']) > 0 || numOf(d['platform_discount_total']) > 0)
                  HelpText('خصومات المطعم: ${money(d['restaurant_discount_total'])} (بيتحملها المطعم) • خصومات سحابة: ${money(d['platform_discount_total'])} (بترجع للمطعم كاملة) • أساس العمولة: ${money(d['commission_base_total'])}'),
                if (numOf(d['partner_delivered_orders']) > 0)
                  HelpText('متجر شريك: ${d['partner_delivered_orders']} طلب بتوصيل سحابة • مبيعات الأكل المتجمعة للمتجر: ${money(d['partner_food_total'])} • تتحول له آخر الشهر ناقص العمولة'),
                if (numOf(d['platform_delivered_orders']) > 0)
                  HelpText('توصيل سحابة الشهر ده: ${d['platform_delivered_orders']} طلب • رسوم التوصيل بتاعتها ${money(d['platform_delivery_fee_total'])} لسحابة • فلوس الأكل اتدفعت للمتجر عند الاستلام من المندوب'),
                if (totals.isEmpty) const HelpText(kBillingEmptyMonth),
                for (final e in totals.entries)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(kEntryKinds[e.key] ?? e.key),
                    subtitle: Text(kEntryKindHelp[e.key] ?? '', style: const TextStyle(fontSize: 11)),
                    trailing: Text(money(e.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                const SectionTitle(kLatestEntries, kLedgerEntriesTip),
                if (entries.isEmpty) const HelpText(kNoEntriesDot),
                for (final e in entries)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${kEntryKinds[e['kind']] ?? e['kind']}${e['order_number'] != null ? ' • طلب #${e['order_number']}' : ''}'),
                    subtitle: Text('${dt(e['created_at'])}${e['note'] != null ? ' • ${e['note']}' : ''}', style: const TextStyle(fontSize: 11)),
                    trailing: e['kind'] == 'delivery_fee'
                        ? Text(money(e['base_amount']), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54))
                        : Text(money(e['amount']), style: TextStyle(fontWeight: FontWeight.bold, color: numOf(e['amount']) >= 0 ? Colors.red.shade700 : kBrand)),
                  ),
              ]),
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text(kClose))],
    );
  }
}
