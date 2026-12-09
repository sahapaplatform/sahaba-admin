import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/delivery_numbers_repo.dart';

/// أرقام التوصيل: التلات قيم مستقلة جنب بعض، كل واحدة بعنوانها.
/// **مفيش أي طرح أو فرق أو «صافي» هنا** — الأرقام كلها من السيرفر زي ما هي،
/// والشاشة قراءة بس. الأجزاء (order_fee / pickup_fee / delivery_fee / كيلومترات)
/// بتتعرض تحت أجر المندوب عشان أي انحراف في جدول الأجر يبان بدل ما يتخبى في رقم واحد.
class DeliveryNumbersPage extends StatefulWidget {
  const DeliveryNumbersPage({super.key, this.repo = const ApiDeliveryNumbersRepo()});
  final DeliveryNumbersRepo repo;

  @override
  State<DeliveryNumbersPage> createState() => _DeliveryNumbersPageState();
}

class _DeliveryNumbersPageState extends State<DeliveryNumbersPage> {
  late Future<DeliveryNumbersData> _future;

  /// تاب «بالمحافظة» بيحتاج كل الصفوف عشان المجاميع تبقى صح، فبنجيبه مرة واحدة
  /// عند أول ما التاب يتفتح بدل ما نجمّع من أول صفحة (٥٠ من ٣٠٨).
  Future<DeliveryNumbersData>? _allFuture;
  bool _byGov = false;

  @override
  void initState() {
    super.initState();
    _future = widget.repo.load();
  }

  void _reload() => setState(() {
        _future = widget.repo.load();
        _allFuture = null;
      });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(
              child: Text(kDeliveryNumbersTitle,
                  style: TextStyle(fontSize: AppText.sizeLg, fontWeight: FontWeight.w800)),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text(kDeliveryNumbersByOrder)),
                ButtonSegment(value: true, label: Text(kDeliveryNumbersByGov)),
              ],
              selected: {_byGov},
              onSelectionChanged: (s) => setState(() => _byGov = s.first),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(onPressed: _reload, icon: const Icon(Icons.refresh), tooltip: kReload),
          ]),
          const SizedBox(height: AppSpacing.xs),
          const Text(kDeliveryNumbersNote,
              style: TextStyle(fontSize: AppText.sizeXs, color: kInkMuted)),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: FutureBuilder<DeliveryNumbersData>(
              future: _byGov ? (_allFuture ??= widget.repo.loadAll()) : _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(kDeliveryNumbersFailed, style: const TextStyle(color: kDanger)),
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton(onPressed: _reload, child: const Text(kReload)),
                    ]),
                  );
                }
                final page = snap.data!;
                if (page.rows.isEmpty) {
                  return const Center(child: Text(kDeliveryNumbersEmpty));
                }
                return _byGov ? _govTable(page) : _orderList(page);
              },
            ),
          ),
        ]),
      );

  // ===== بالأوردر =====
  Widget _orderList(DeliveryNumbersData page) => ListView.separated(
        itemCount: page.rows.length,
        separatorBuilder: (_, _) => const Divider(height: 20),
        itemBuilder: (_, i) {
          final r = page.rows[i];
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('#${r['order_number'] ?? '-'}',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(width: AppSpacing.sm),
              Text('${r['status'] ?? ''}', style: const TextStyle(color: kInkMuted, fontSize: AppText.sizeXs)),
              const SizedBox(width: AppSpacing.sm),
              Text(_govName(page.govNames, r['pay_governorate']),
                  style: const TextStyle(color: kInkMuted, fontSize: AppText.sizeXs)),
              const Spacer(),
              Text(dt(r['created_at']), style: const TextStyle(color: kInkMuted, fontSize: AppText.sizeXs)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            _threeBlocks(r),
            if (_beforeFix(page, r))
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(kDeliveryNumbersBeforeFix,
                    style: const TextStyle(color: kWarn, fontSize: AppText.sizeXs)),
              ),
            if (r['km_missing'] == true || r['gov_missing'] == true)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  [
                    if (r['km_missing'] == true) kDeliveryNumbersKmMissing,
                    if (r['gov_missing'] == true) kDeliveryNumbersGovMissing,
                  ].join(' · '),
                  style: const TextStyle(color: kWarn, fontSize: AppText.sizeXs),
                ),
              ),
          ]);
        },
      );

  // ===== بالمحافظة =====
  bool _hasParts(Map<String, dynamic>? p) =>
      p != null && (p['order_fee'] != null || p['pickup_fee'] != null || p['delivery_fee'] != null);

  String _km(dynamic v) => v == null ? '-' : '$v';

  /// الأوردر اتحسب قبل تصحيح البيانات؟ السيرفر ممكن يقولها صريح لكل صف
  /// (`pricing_before_fix`)، وإلا بنقارن وقت الأوردر بوقت التصحيح.
  bool _beforeFix(DeliveryNumbersData page, Map<String, dynamic> r) {
    if (r['pricing_before_fix'] is bool) return r['pricing_before_fix'] as bool;
    final fix = page.dataFixAt;
    final at = DateTime.tryParse('${r['created_at'] ?? ''}');
    if (fix == null || at == null) return false;
    return at.isBefore(fix);
  }

  String _govName(Map<String, String> names, dynamic id) =>
      id == null ? kDeliveryNumbersNoGov : (names['$id'] ?? '$id');

  Widget _govTable(DeliveryNumbersData page) {
    final rows = page.rows;
    // تجميع لنفس العمود بس (مفيش أي طرح بين الأعمدة): كل محافظة ومجموع كل قيمة لوحدها.
    final byGov = <String, List<Map<String, dynamic>>>{};
    for (final r in rows) {
      final g = _govName(page.govNames, r['pay_governorate']);
      byGov.putIfAbsent(g, () => []).add(r);
    }
    final keys = byGov.keys.toList()..sort();
    return ListView.separated(
      // +١: سطر بيقول المجاميع محسوبة على كام أوردر من إجمالي كام، عشان الرقم
      // يبان على كل الداتا مش على صفحة واحدة.
      itemCount: keys.length + 1,
      separatorBuilder: (_, _) => const Divider(height: 20),
      itemBuilder: (_, i) {
        if (i == 0) {
          return Text(
            '${kDeliveryNumbersGovBasis}: ${rows.length} / ${page.total} $kDeliveryNumbersOrders',
            style: const TextStyle(fontSize: AppText.sizeXs, color: kInkMuted),
          );
        }
        final g = keys[i - 1];
        final list = byGov[g]!;
        num sum(String f) => list.fold<num>(0, (a, r) => a + numOf(r[f]));
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(g, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(width: AppSpacing.sm),
            Text('${list.length} $kDeliveryNumbersOrders',
                style: const TextStyle(color: kInkMuted, fontSize: AppText.sizeXs)),
          ]),
          const SizedBox(height: AppSpacing.sm),
          _threeBlocks({
            'collected_delivery': sum('collected_delivery'),
            'collected_service': sum('collected_service'),
            'courier_pay': sum('courier_pay'),
            'commission': sum('commission'),
            'platform_discount': sum('platform_discount'),
          }, aggregated: true),
        ]);
      },
    );
  }

  /// التلات أرقام: كل واحد في بلوك لوحده، ومفيش أي عملية حسابية بينهم.
  Widget _threeBlocks(Map<String, dynamic> r, {bool aggregated = false}) {
    final parts = r['parts'] is Map ? Map<String, dynamic>.from(r['parts'] as Map) : null;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: _block(kDeliveryNumbersCustomerPaid, [
          (kDeliveryNumbersDelivery, money(r['collected_delivery'])),
          (kDeliveryNumbersService, money(r['collected_service'])),
        ]),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: _block(kDeliveryNumbersCourierPay, [
          // السيرفر بيرجّع parts ككائن قيمه null للأوردر اللي لسه مش مسلّم،
          // فبنقول «لسه مفيش أجر» بدل ما نكتب صفر. الأوردر المسلّم اللي
          // أجزاؤه مش راجعة ليه كلام تاني، عشان ميبقاش الواحد فاكر إنه لسه متسلّمش.
          // في تاب «بالمحافظة» مفيش parts (الصف مجموع من أوردرات كتير) فبنعرض
          // مجموع courier_pay — من غير ما نقول «لسه مفيش أجر».
          if (aggregated) ...[
            (kDeliveryNumbersTotal, money(r['courier_pay'])),
          ] else if (_hasParts(parts)) ...[
            (kDeliveryNumbersTotal, money(r['courier_pay'])),
            (kDeliveryNumbersOrderFee, money(parts!['order_fee'])),
            (kDeliveryNumbersPickupFee, money(parts['pickup_fee'])),
            (kDeliveryNumbersDeliveryFee, money(parts['delivery_fee'])),
            (kDeliveryNumbersPickupKm, _km(parts['pickup_km'])),
            (kDeliveryNumbersDeliveryKm, _km(parts['delivery_km'])),
          ] else if ('${r['status'] ?? ''}' == 'delivered')
            (kDeliveryNumbersPartsMissing, '')
          else
            (kDeliveryNumbersNoPayYet, ''),
        ]),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: _block(kDeliveryNumbersStoreCharged, [
          (kDeliveryNumbersCommission, money(r['commission'])),
          (kDeliveryNumbersPlatformDiscount, money(r['platform_discount'])),
        ]),
      ),
    ]);
  }

  Widget _block(String title, List<(String, String)> rows) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: kLine),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.sizeSm)),
          const SizedBox(height: AppSpacing.xs),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(children: [
                Expanded(
                  child: Text(r.$1,
                      style: const TextStyle(fontSize: AppText.sizeXs, color: kInkMuted)),
                ),
                Text(r.$2, style: const TextStyle(fontSize: AppText.sizeXs, fontWeight: FontWeight.w600)),
              ]),
            ),
        ]),
      );
}
