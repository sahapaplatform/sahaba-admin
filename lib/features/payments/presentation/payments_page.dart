import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/payments_repo.dart';
import '../state/payments_cubit.dart';

/// سجل المدفوعات: كل عملية دفع على مستوى المنصة مع فلتر متجر وفلتر حالة.
/// الويدجت بيرسم PaymentsState بس، والنداءات كلها فى PaymentsCubit.
class PaymentsPage extends StatelessWidget {
  /// embedded = بتتعرض جوه صفحة التقارير الواحدة (من غير هيدر مكرر).
  final bool embedded;

  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final PaymentsRepo? repo;
  const PaymentsPage({super.key, this.embedded = false, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => PaymentsCubit(repo: repo),
        child: _PaymentsView(embedded: embedded),
      );
}

const _st = {
  'paid': kPaySuccess,
  'failed': kPayFailed,
  'pending': kPayPending,
  'refunded': kPayRefunded,
  'refund_pending': kPayRefundPending,
  'under_review': kPayUnderReview,
};

String _rname(List<Map<String, dynamic>> rs, String? id) {
  for (final r in rs) {
    if (r['id'] == id) return '${r['name']}';
  }
  return '';
}

/// أسباب فشل الدفع بالعربي بدل الرموز الإنجليزية الخام من بوابة الدفع.
/// أي كود مش في الخريطة بيطلع نص مفهوم، والكود الأصلي بيفضل في تفاصيل الدفعة.
String _failAr(String r) => kPayFailAr[r] ?? kPayFailUnknown;

Widget _statusPill(String s) {
  final col = s == 'paid'
      ? kSuccessText
      : s == 'failed'
          ? kDanger
          : s == 'refund_pending'
              ? kOrangeDeep
              : s == 'refunded'
              ? kSlate
              : s == 'under_review'
                  ? kVioletDeep
                  : kAmberInk;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    decoration: BoxDecoration(color: col.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(AppRadius.sm)),
    child: Text(_st[s] ?? s, style: TextStyle(color: col, fontSize: AppText.sizeXs, fontWeight: FontWeight.w700)),
  );
}

class _PaymentsView extends StatelessWidget {
  final bool embedded;
  const _PaymentsView({required this.embedded});

  /// استرداد بضغطة لدفعة تحت المراجعة: السؤال الأول «مين اللي هيتحمّل المبلغ؟»
  /// لأنه إجبارى على السيرفر (`funded_by`)، والتأكيد إن الفلوس مش بترجع بعده.
  Future<void> _refund(BuildContext context, Map<String, dynamic> p) async {
    final fundedBy = await _askFundedBy(context);
    if (fundedBy == null || !context.mounted) return;
    final (msg, isError) =
        await context.read<PaymentsCubit>().refund(p, fundedBy: fundedBy);
    if (!context.mounted || msg.isEmpty) return;
    toast(context, msg, error: isError);
  }

  /// اختيار إجبارى: المتجر يتحمّل ولا سحابة. بيرجع `store`/`sahaba` أو null لو اتقفل.
  Future<String?> _askFundedBy(BuildContext context) async {
    String? who;
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setLocal) => FormDialog(
          title: kRefundFundedBy,
          cancelLabel: kBack,
          confirmLabel: kPayRefund,
          onConfirm: () {
            if (who == null) {
              setLocal(() => err = kRefundFundedByRequired);
              return;
            }
            Navigator.pop(c, true);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in const [
                ('store', kRefundFundedByStore, Icons.storefront),
                ('sahaba', kRefundFundedBySahaba, Icons.cloud),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: InkWell(
                    onTap: () => setLocal(() {
                      who = e.$1;
                      err = null;
                    }),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: who == e.$1 ? kSuccessText : kInkMuted,
                            width: who == e.$1 ? 2 : 1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Row(children: [
                        Icon(e.$3, size: 18),
                        const SizedBox(width: AppSpacing.sm),
                        Text(e.$2,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(err!,
                      style: const TextStyle(color: kDanger, fontSize: AppText.sizeXs)),
                ),
              Text(kPayRefundBody,
                  style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
            ],
          ),
        ),
      ),
    );
    return ok == true ? who : null;
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<PaymentsCubit, PaymentsState>(
        builder: (context, s) {
          final c = context.read<PaymentsCubit>();
          return PullToRefresh(
            onRefresh: c.reload,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (embedded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
                  child: Row(children: [
                    RestaurantPicker(restaurants: s.restaurants, value: s.rid, onChanged: c.setRestaurant),
                    IconButton(onPressed: c.reload, icon: const Icon(Icons.refresh), tooltip: kRefresh),
                  ]),
                )
              else
                PageHeader(kPaymentsLog, actions: [
                  RestaurantPicker(restaurants: s.restaurants, value: s.rid, onChanged: c.setRestaurant),
                  IconButton(onPressed: c.reload, icon: const Icon(Icons.refresh)),
                ]),
              Expanded(
                child: Loader<PaymentsPayload>(
                  future: s.future,
                  onRetry: c.load,
                  builder: (payload) {
                    final ps = [...payload.rows, ...s.older];
                    final filtered =
                        s.statusFilter == 'all' ? ps : ps.where((p) => '${p['status']}' == s.statusFilter).toList();
                    return ListView(padding: pagePad(context, top: 16), children: [
                      DSection(kPaymentsLog, Icons.account_balance_wallet_outlined, [
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Wrap(spacing: 8, children: [
                            ChoiceChip(
                                label: const Text(kAll),
                                selected: s.statusFilter == 'all',
                                onSelected: (_) => c.setFilter('all')),
                            for (final e in _st.entries)
                              ChoiceChip(
                                  // عدّاد «تحتاج مراجعة» من السيرفر: كل الدفعات على المنصة،
                                  // مش المتجر المختار فى الفلتر.
                                  label: Text(e.key == 'under_review'
                                      ? '${e.value} (${payload.reviewCount}) $kReviewScopeAllStores'
                                      : e.value),
                                  selected: s.statusFilter == e.key,
                                  onSelected: (_) => c.setFilter(e.key)),
                          ]),
                        ),
                        if (filtered.isEmpty)
                          emptyState(s.statusFilter == 'all' ? kPayEmpty : kPayEmptyStatus)
                        else
                          for (final p in filtered)
                            Card(
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                ListTile(
                                title: Text(
                                    'طلب #${p['order_number_snapshot']}  •  ${_rname(s.restaurants, p['restaurant_id'] as String?)}'),
                                subtitle: Tooltip(
                                  // الكود الأصلي من بوابة الدفع بيفضل هنا للدعم،
                                  // واللي الأدمن بيقراه عربي.
                                  message: p['failure_reason'] == null
                                      ? ''
                                      : '$kPayFailCodeTip${p['failure_reason']}',
                                  child: Text([
                                    dt(p['created_at']),
                                    payMethodAr['${p['payment_method']}'] ?? '${p['payment_method']}',
                                    if (p['failure_reason'] != null) _failAr('${p['failure_reason']}'),
                                    if (p['received_amount'] != null)
                                      '$kPayReceived ${money(p['received_amount'])}',
                                  ].join('  •  ')),
                                ),
                                trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(money(p['amount']), style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: AppSpacing.xs),
                                      _statusPill('${p['status']}'),
                                    ]),
                                ),
                                if ('${p['status']}' == 'under_review')
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
                                    child: Row(children: [
                                      // المبلغ اللي هيرجع فعلاً هو received_amount لو موجود،
                                      // مش amount اللي مكتوب فوق بخط عريض (قرار 2026-12-07).
                                      Text(
                                        '$kRefundWillReturn ${money(p['received_amount'] ?? p['amount'])}',
                                        style: const TextStyle(fontWeight: FontWeight.w800),
                                      ),
                                      const Spacer(),
                                      FilledButton.tonalIcon(
                                        onPressed: () => _refund(context, p),
                                        icon: const Icon(Icons.undo, size: 16),
                                        label: const Text(kPayRefund),
                                      ),
                                    ]),
                                  ),
                              ]),
                            ),
                      ], hint: '$kPayStatusesTip $kPayReviewTip'),
                      if (s.hasMore || s.moreError)
                        _LoadOlder(s: s, onTap: c.loadOlder, shown: filtered.length),
                    ]);
                  },
                ),
              ),
            ]),
          );
        },
      );
}

/// «حمّل الأقدم»: نفس زرار شاشة السجل والطلبات بالظبط (عدد المعروض + الزر + الفشل).
class _LoadOlder extends StatelessWidget {
  const _LoadOlder({required this.s, required this.onTap, required this.shown});
  final PaymentsState s;
  final VoidCallback onTap;
  final int shown;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(children: [
          if (s.moreError)
            Text(kAuditLoadOlderFailed, style: const TextStyle(fontSize: 12, color: kInkSoft)),
          Text('$kAuditShownRows$shown', style: const TextStyle(fontSize: 11.5, color: kInkMuted)),
          const SizedBox(height: AppSpacing.xs),
          s.loadingMore
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : OutlinedButton(onPressed: onTap, child: const Text(kAuditLoadOlder)),
        ]),
      );
}
