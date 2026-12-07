import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/ads_repo.dart';
import '../state/ads_cubit.dart';

/// الإعلانات: المتاجر المميزة. البلوك هو المنتج الوحيد — مفيش مستويات ومفيش سعر تانى.
/// كل الأرقام من السيرفر: إجمالى الحملة، المتبقى، رصيد المتجر. الشاشة مش بتحسب فلوس بنفسها.
/// التحصيل بيطلب مبلغ ومرجع إجبارى، والاسترداد بيورى المتبقى ويمنع أى مبلغ أكبر منه.
/// الشاشة بترسم AdsState بس، والنداءات كلها فى AdsCubit.
/// الـTabController بس هو اللى بيفضل فى الويدجت (تحكّم عرض، مش منطق).
class AdsPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final AdsRepo? repo;
  const AdsPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AdsCubit(repo: repo),
    child: const _AdsView(),
  );
}

class _AdsView extends StatefulWidget {
  const _AdsView();

  @override
  State<_AdsView> createState() => _AdsViewState();
}

class _AdsViewState extends State<_AdsView>
    with SingleTickerProviderStateMixin {
  late final TabController _t = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  String _money(dynamic v) {
    if (v == null) return '-';
    final n = numOf(v);
    return '${n.toStringAsFixed(0)} ج.م';
  }

  String _status(String s) {
    switch (s) {
      case 'active':
        return kRunning;
      case 'pending':
        return kAwaitingCollection;
      case 'finished':
        return kFinished;
      case 'refunded':
        return kPayRefunded;
      case 'cancelled':
        return kCancelledF;
      default:
        return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdsCubit, AdsState>(
      builder: (context, s) => Column(
        children: [
          TabBar(
            controller: _t,
            tabs: const [
              Tab(text: kCampaigns),
              Tab(text: kLedger),
              Tab(text: kNavGroupSettings),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _t,
              children: [_campaigns(s), _ledgerTab(s), _settings(s)],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- الحملات ----------------
  Widget _campaigns(AdsState s) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _newCampaign(),
                icon: const Icon(Icons.add),
                label: const Text(kCampaignNew),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: s.campaigns,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(child: Text(errText(snap.error ?? '')));
              }
              final l = snap.data ?? const [];
              if (l.isEmpty) {
                return const Center(child: Text(kCampaignsEmpty));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                itemCount: l.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _campaignCard(l[i]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _campaignCard(Map<String, dynamic> c) {
    final name = '${c['restaurant_name'] ?? '-'}';
    final cat = c['category_id'] == null
        ? kAllCategories
        : '${c['category_name'] ?? '-'}';
    final status = '${c['status'] ?? ''}';
    final remaining = c['campaign_balance'];
    final total = c['total_amount'];
    final days = '${c['days_used'] ?? 0}/${c['days_purchased'] ?? 0}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                Chip(label: Text(_status(status))),
              ],
            ),
            const SizedBox(height: 4),
            Text('$cat  •  أيام: $days'),
            const SizedBox(height: 4),
            Text('الإجمالى: ${_money(total)}   المتبقى: ${_money(remaining)}'),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _fund(c),
                  child: const Text(kCollect),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _refund(c),
                  child: const Text(kRefund),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _ledgerSheet(c),
                  child: const Text(kLedger),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- تحصيل ----------------
  Future<void> _fund(Map<String, dynamic> c) async {
    final total = numOf(c['total_amount']);
    final remaining = numOf(c['campaign_balance']);
    final amount = TextEditingController(
      text: remaining > 0
          ? remaining.toStringAsFixed(0)
          : total.toStringAsFixed(0),
    );
    final ref = TextEditingController();
    final paidOn = TextEditingController();
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text(kConfirmCollection),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Text('إجمالى الحملة: ${_money(total)}'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text('المتبقى قبل القيد: ${_money(remaining)}'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: kCollectedAmount),
              ),
              TextField(
                controller: ref,
                decoration: const InputDecoration(
                  labelText: kReferenceRequired,
                ),
              ),
              TextField(
                controller: paidOn,
                decoration: const InputDecoration(
                  labelText: kCollectionDateHint,
                ),
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(err!, style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(kAuditActionCancel),
            ),
            FilledButton(
              onPressed: () {
                if (ref.text.trim().isEmpty) {
                  setLocal(() => err = kReferenceRequiredTip);
                  return;
                }
                if (num.tryParse(amount.text.trim()) == null) {
                  setLocal(() => err = kAmountInvalid);
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text(kConfirm),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final res = await context.read<AdsCubit>().fund(
      campaignId: '${c['id']}',
      amount: num.parse(amount.text.trim()),
      ref: ref.text.trim(),
      paidOn: paidOn.text.trim().isEmpty ? null : paidOn.text.trim(),
    );
    if (mounted && res.$1 != null) toast(context, res.$1!, error: res.$2);
  }

  // ---------------- استرداد ----------------
  Future<void> _refund(Map<String, dynamic> c) async {
    final remaining = numOf(c['campaign_balance']);
    final amount = TextEditingController();
    final ref = TextEditingController();
    final reason = TextEditingController();
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text(kRefund),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Text('المتبقى فى الحملة: ${_money(remaining)}'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: kRefundAmount),
              ),
              TextField(
                controller: ref,
                decoration: const InputDecoration(
                  labelText: kReferenceRequiredShort,
                ),
              ),
              TextField(
                controller: reason,
                decoration: const InputDecoration(
                  labelText: kReasonRequiredDash,
                ),
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(err!, style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(kAuditActionCancel),
            ),
            FilledButton(
              onPressed: () {
                final v = num.tryParse(amount.text.trim());
                if (v == null || v <= 0) {
                  setLocal(() => err = kAmountInvalid);
                  return;
                }
                if (v > remaining) {
                  setLocal(
                    () => err = 'المبلغ أكبر من المتبقى (${_money(remaining)})',
                  );
                  return;
                }
                if (ref.text.trim().isEmpty || reason.text.trim().isEmpty) {
                  setLocal(() => err = kReferenceAndReasonRequired);
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text(kConfirm),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final res = await context.read<AdsCubit>().refund(
      campaignId: '${c['id']}',
      amount: num.parse(amount.text.trim()),
      ref: ref.text.trim(),
      reason: reason.text.trim(),
    );
    if (mounted && res.$1 != null) toast(context, res.$1!, error: res.$2);
  }

  // ---------------- حملة جديدة ----------------
  Future<void> _newCampaign() async {
    final st = context.read<AdsCubit>().state;
    if (st.stores.isEmpty || st.categories.isEmpty) {
      toast(context, kLoadingStores, error: true);
      return;
    }
    String? rid;
    // «كل التصنيفات» مفتاح محلى فى الفورم؛ بيتبعت للسيرفر category_id = null
    const allKey = '__all__';
    String? cid = allKey;
    final days = TextEditingController(text: '3');
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text(kCampaignNew),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: rid,
                decoration: const InputDecoration(labelText: kStore),
                items: st.stores
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: '${s['id']}',
                        child: Text('${s['name'] ?? '-'}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => rid = v),
              ),
              DropdownButtonFormField<String>(
                value: cid,
                decoration: const InputDecoration(labelText: kTaxonomySection),
                items: [
                  const DropdownMenuItem<String>(
                    value: allKey,
                    child: Text(kAllCategories),
                  ),
                  ...st.categories.map(
                    (s) => DropdownMenuItem<String>(
                      value: '${s['id']}',
                      child: Text('${s['name_ar'] ?? s['name'] ?? '-'}'),
                    ),
                  ),
                ],
                onChanged: (v) => setLocal(() => cid = v),
              ),
              TextField(
                controller: days,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: kDaysCount),
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(err!, style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(kAuditActionCancel),
            ),
            FilledButton(
              onPressed: () {
                if (rid == null || cid == null) {
                  setLocal(() => err = kPickStoreAndCategory);
                  return;
                }
                if (num.tryParse(days.text.trim()) == null) {
                  setLocal(() => err = kDaysInvalid);
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text(kCreate),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final res = await context.read<AdsCubit>().createCampaign(
      restaurantId: rid!,
      categoryId: cid == allKey ? null : cid,
      days: num.parse(days.text.trim()).toInt(),
    );
    if (mounted && res.$1 != null) toast(context, res.$1!, error: res.$2);
  }

  // ---------------- الدفتر ----------------
  Widget _ledgerTab(AdsState s) {
    return FutureBuilder(
      future: s.ledger,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError)
          return Center(child: Text(errText(snap.error ?? '')));
        final l = snap.data?.entries ?? const <Map<String, dynamic>>[];
        if (l.isEmpty) return const Center(child: Text(kLedgerEmpty));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: l.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final e = l[i];
            return ListTile(
              dense: true,
              title: Text('${e['kind'] ?? ''}  ${_money(e['amount'])}'),
              subtitle: Text('${e['ref'] ?? ''}  ${e['reason'] ?? ''}'),
              trailing: Text(dOnly(e['created_at'])),
            );
          },
        );
      },
    );
  }

  Future<void> _ledgerSheet(Map<String, dynamic> c) async {
    List<Map<String, dynamic>> entries = [];
    num? balance;
    try {
      final r = await context.read<AdsCubit>().campaignLedger('${c['id']}');
      entries = r.entries;
      balance = r.balance;
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return;
    }
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'دفتر الحملة — ${c['restaurant_name'] ?? ''}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (balance != null) Text('رصيد المتجر: ${_money(balance)}'),
            const SizedBox(height: 8),
            SizedBox(
              height: 320,
              child: entries.isEmpty
                  ? const Center(child: Text(kNoEntries))
                  : ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final e = entries[i];
                        return ListTile(
                          dense: true,
                          title: Text(
                            '${e['kind'] ?? ''}  ${_money(e['amount'])}',
                          ),
                          subtitle: Text(
                            '${e['ref'] ?? ''}  ${e['reason'] ?? ''}',
                          ),
                          trailing: Text(dOnly(e['created_at'])),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- الإعدادات ----------------
  Widget _settings(AdsState s) {
    return FutureBuilder(
      future: s.config,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError)
          return Center(child: Text(errText(snap.error ?? '')));
        final c = snap.data ?? const <String, dynamic>{};
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                title: const Text(kDailyPrice),
                trailing: Text(_money(c['daily_price'])),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text(kAdsMinDays),
                trailing: Text('${c['min_days'] ?? '-'}'),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text(kStoresWithCustomPrice),
                trailing: Text('${c['stores_with_own_price'] ?? 0}'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(kAdsPriceTip),
            ),
          ],
        );
      },
    );
  }
}
