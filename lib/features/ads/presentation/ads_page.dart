import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import 'fund_prompt.dart';
import '../domain/ad_ledger_labels.dart';
import '../domain/ads_prices_repo.dart';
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

  /// الشاشة اتفتحت من `/campaigns/new`: تفتح حوار «حملة جديدة» أول ما الداتا توصل.
  final bool openNew;
  const AdsPage({super.key, this.repo, this.openNew = false});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AdsCubit(repo: repo),
    child: _AdsView(openNew: openNew),
  );
}

class _AdsView extends StatefulWidget {
  final bool openNew;
  const _AdsView({this.openNew = false});

  @override
  State<_AdsView> createState() => _AdsViewState();
}

class _AdsViewState extends State<_AdsView>
    with SingleTickerProviderStateMixin {
  late final TabController _t = TabController(length: 3, vsync: this);

  /// الحوار بيفتح مرة واحدة بس، مهما الشاشة اتبنت تاني.
  bool _openedNew = false;

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  // تنسيق واحد لكل الفلوس في اللوحة: money() من core. كان هنا toStringAsFixed(0)
  // فكان بيقرّب (١٢٨٫٠٧ → ١٢٨) والباقي بيقطع (١٢٨٫٧ → ١٢٨٫٧٠) — نفس الرقم بشكلين.
  String _money(dynamic v) => v == null ? '-' : money(v);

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
      case 'rejected':
        return kAdsRejected;
      default:
        return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    // `/campaigns/new`: الحوار بيفتح أول ما المتاجر والتصنيفات توصل — قبل كده
    // `_newCampaign` بيقول «بيجهّز المتاجر» ومحدش بيفتح حاجة.
    final st = context.watch<AdsCubit>().state;
    if (widget.openNew && !_openedNew && st.stores.isNotEmpty && st.categories.isNotEmpty) {
      _openedNew = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _newCampaign();
      });
    }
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
  /// فلتر حالة الحملات: null = الكل.
  static const _filters = <(String?, String)>[
    (null, kAdsFilterAll),
    ('pending', kAdsFilterPending),
    ('active', kAdsFilterActive),
    ('rejected', kAdsFilterRejected),
    ('finished', kAdsFilterFinished),
  ];

  Widget _campaigns(AdsState s) {
    final cubit = context.read<AdsCubit>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final f in _filters)
                      ChoiceChip(
                        label: Text(f.$2),
                        selected: s.statusFilter == f.$1,
                        onSelected: (_) => cubit.setFilter(f.$1),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SearchBox(
                hint: kAdsCampaignSearchHint,
                onChanged: cubit.setQuery,
              ),
              const SizedBox(width: AppSpacing.sm),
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
                return const AppSpinner.page();
              }
              if (snap.hasError) {
                return Center(child: Text(errText(snap.error ?? '')));
              }
              final l = snap.data ?? const [];
              if (l.isEmpty) {
                return Center(
                  child: Text(
                    s.statusFilter == null ? kCampaignsEmpty : kAdsFilterEmpty,
                  ),
                );
              }
              // البحث بيطابق اسم المتجر ورقمه وتليفون صاحبه
              final shown = filterRowsByStore(l, s.query, s.stores);
              if (shown.isEmpty) {
                return Center(child: Text(kAdsCampaignNoMatch));
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
                itemCount: shown.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) => _campaignCard(shown[i]),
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
        padding: const EdgeInsets.all(AppSpacing.md),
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
                      fontSize: AppText.sizeLg,
                    ),
                  ),
                ),
                Chip(label: Text(_status(status))),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('$cat  •  أيام: $days'),
            const SizedBox(height: AppSpacing.xs),
            Text('الإجمالى: ${_money(total)}   المتبقى: ${_money(remaining)}'),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _fund(c),
                  child: const Text(kCollect),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => _refund(c),
                  child: const Text(kRefund),
                ),
                const SizedBox(width: AppSpacing.sm),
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
    final p = await promptFunding(context, total: total, remaining: remaining);
    if (p == null || !mounted) return;
    final res = await context.read<AdsCubit>().fund(
      campaignId: '${c['id']}',
      amount: p.amount,
      ref: p.ref,
      paidOn: p.paidOn,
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
        builder: (ctx, setLocal) => FormDialog(
title: kRefund,
cancelLabel: kAuditActionCancel,
confirmLabel: kConfirm,
onConfirm: () {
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
child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Text('المتبقى فى الحملة: ${_money(remaining)}'),
              ),
              const SizedBox(height: AppSpacing.md),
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
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(err!, style: const TextStyle(color: kDanger)),
                ),
            ],
          )),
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
    // المتجر المحذوف بيتم أرشفته (`archived_at`) وبيعود في نفس الليستة،
    // فبيتجاهل هنا: مينفعش تعمل حملة على متجر محذوف.
    final liveStores = st.stores.where((x) => x['archived_at'] == null).toList();
    String? rid;
    // «كل التصنيفات» مفتاح محلى فى الفورم؛ بيتبعت للسيرفر category_id = null
    const allKey = '__all__';
    String? cid = allKey;
    // الأسعار من نفس الـendpoint بتاع شاشة أسعار الإعلانات — الواجهة مش بتحسب سعر.
    final prices = <String, num>{};
    num? allPrice;
    try {
      final cfg = await const ApiAdsPricesRepo().prices();
      if (cfg['all_daily_price'] is num) allPrice = cfg['all_daily_price'] as num;
      for (final c in ((cfg['categories'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
        final id = '${c['category_id'] ?? c['id'] ?? ''}';
        final v = c['effective_price'] ?? c['daily_price'];
        if (id.isNotEmpty && v is num) prices[id] = v;
      }
    } catch (_) {
      // لو الأسعار مش راجعة، الفورم بيفتح عادى من غير سطر السعر بدل ما يقفل.
    }
    num? priceFor(String? id) => id == allKey ? allPrice : (id == null ? null : prices[id]);
    String priceLine(String? id) {
      final v = priceFor(id);
      return v == null ? kAdsPriceUnknown : '$kAdsPricePerDay: ${money(v)}/يوم';
    }
    if (!mounted) return;
    final days = TextEditingController(text: '3');
    String? err;
    /// الإجمالي = عدد الأيام × سعر اليوم، من نفس رقم السيرفر (مش رقم تانى).
    String totalLine(String? id) {
      final v = priceFor(id);
      final n = num.tryParse(days.text.trim());
      if (v == null || n == null || n <= 0) return '$kAdsCampaignTotal: $kAdsPriceUnknown';
      return '$kAdsCampaignTotal: ${money(v * n)}  ($n × ${money(v)})';
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => FormDialog(
title: kCampaignNew,
cancelLabel: kAuditActionCancel,
confirmLabel: kCreate,
onConfirm: () {
                if (rid == null || cid == null) {
                  setLocal(() => err = kPickStoreAndCategory);
                  return;
                }
                if (num.tryParse(days.text.trim()) == null) {
                  setLocal(() => err = kDaysInvalid);
                  return;
                }
                // مفيش سعر = مفيش حملة. قبل كده كان الحوار بيقفل والحملة
                // مبتتعملش والرسالة مبتظهرش، فالأدمن كان فاكر إنه عمل حملة.
                if (priceFor(cid) == null) {
                  setLocal(() => err = kAdsPriceUnavailableBlock);
                  return;
                }
                Navigator.pop(ctx, true);
              },
child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: rid,
                decoration: const InputDecoration(labelText: kStore),
                items: liveStores
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: '${s['id']}',
                        child: Text('${s['name'] ?? '-'}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setLocal(() => rid = v),
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: DropdownButtonFormField<String>(
                  initialValue: cid,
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
              ),
              // كل خانة في سطر لوحدها: قبل كده سطر السعر كان ملزوق فوق ليبل
              // «عدد الأيام» والنصين كانوا بيراكبوا بعض.
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: TextField(
                  controller: days,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setLocal(() {}),
                  decoration: const InputDecoration(labelText: kDaysCount),
                ),
              ),
              // السعر قبل التأكيد، من السيرفر مش محسوب هنا.
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    priceLine(cid),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    totalLine(cid),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(err!, style: const TextStyle(color: kDanger)),
                ),
            ],
          )),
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
          return const AppSpinner.page();
        }
        if (snap.hasError) {
          return Center(child: Text(errText(snap.error ?? '')));
        }
        final l = [...?snap.data?.entries, ...s.ledgerOlder];
        if (l.isEmpty) return const Center(child: Text(kLedgerEmpty));
        // العداد بيفضل آخر صف في القايمة دايمًا، وزرار «حمّل الأقدم» بيظهر
        // بس لما فيه قيود أقدم (وبيختفي لما القائمة تخلص).
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: l.length + 1,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            if (i == l.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Column(
                  children: [
                    if (s.ledgerMoreError)
                      Text(
                        kAuditLoadOlderFailed,
                        style: const TextStyle(fontSize: 12, color: kInkSoft),
                      ),
                    Text(
                      '$kAuditShownRows${l.length}',
                      style: const TextStyle(fontSize: 11.5, color: kInkMuted),
                    ),
                    if (s.ledgerHasMore) ...[
                      const SizedBox(height: AppSpacing.xs),
                      s.ledgerLoadingMore
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : OutlinedButton(
                              onPressed: context.read<AdsCubit>().loadLedgerOlder,
                              child: const Text(kAuditLoadOlder),
                            ),
                    ],
                  ],
                ),
              );
            }
            final e = l[i];
            return ListTile(
              dense: true,
              title: Text('${adLedgerKindLabel(e['kind'])}  ${_money(e['amount'])}'),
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'دفتر الحملة — ${c['restaurant_name'] ?? ''}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (balance != null) Text('رصيد المتجر: ${_money(balance)}'),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: AppSizes.panel,
              child: entries.isEmpty
                  ? const Center(child: Text(kNoEntries))
                  : ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final e = entries[i];
                        return ListTile(
                          dense: true,
                          title: Text(
                            '${adLedgerKindLabel(e['kind'])}  ${_money(e['amount'])}',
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
          return const AppSpinner.page();
        }
        if (snap.hasError) {
          return Center(child: Text(errText(snap.error ?? '')));
        }
        final c = snap.data ?? const <String, dynamic>{};
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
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
              padding: EdgeInsets.all(AppSpacing.md),
              child: Text(kAdsPriceTip),
            ),
          ],
        );
      },
    );
  }
}
