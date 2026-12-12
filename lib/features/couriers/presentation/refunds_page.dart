import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/refunds_repo.dart';
import '../state/refunds_cubit.dart';

/// شاشة "الاستردادات": فلوس الطلبات المدفوعة أونلاين اللي بترجع للعميل أوتوماتيك لما الطلب يتلغى (غير فشل العميل بعد الاستلام).
/// الداتا: GET admin/refunds، POST admin/refunds/:id/retry (للي فشل بس).
/// الشاشة بترسم RefundsState بس، والنداءات كلها فى RefundsCubit.
class RefundsPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final RefundsRepo? repo;
  const RefundsPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RefundsCubit(repo: repo),
    child: const _RefundsView(),
  );
}

const _statusAr = {
  'pending': kWaiting,
  'processing': kInProgress,
  'succeeded': kRefundedDone,
  'failed': kFailed,
  'closed': kRefundClosed,
};

/// اسم المتجر مش بيرجع من الـAPI لحد دلوقتي: لو موجود بنعرضه، ولو مش موجود الشاشة شغالة عادي.
String _orderLine(Map<String, dynamic> r) {
  final store = '${r['restaurant_name'] ?? ''}'.trim();
  final num = '#${r['order_number']}';
  return 'طلب ${store.isEmpty ? num : '$num — $store'}';
}

class _RefundsView extends StatelessWidget {
  const _RefundsView();

  Future<void> _retry(BuildContext context, Map<String, dynamic> r) async {
    final res = await context.read<RefundsCubit>().retry(r['id'] as String);
    if (res != null && context.mounted) toast(context, res.$1, error: res.$2);
  }

  Widget _card(BuildContext context, Map<String, dynamic> r, bool busy) {
    final st = '${r['status']}';
    final failed = st == 'failed';
    return Card(
      child: ListTile(
        title: Text('${_orderLine(r)}  •  ${money(r['amount'])}'),
        subtitle: Text(
          '${_statusAr[st] ?? st}${failed && r['error'] != null ? ' (${r['error']})' : ''}  •  محاولات: ${r['attempts']}',
        ),
        trailing: failed
            ? TextButton(
                onPressed: busy ? null : () => _retry(context, r),
                child: const Text(kRetry),
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<RefundsCubit, RefundsState>(
    builder: (context, s) {
      final c = context.read<RefundsCubit>();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            kNavRefunds,
            actions: [
              IconButton(onPressed: c.load, icon: const Icon(Icons.refresh)),
            ],
          ),
          Expanded(
            child: Loader<List<Map<String, dynamic>>>(
              future: s.future,
              onRetry: c.load,
              builder: (rows) {
                final all = [...rows, ...s.older];
                return all.isEmpty
                    ? emptyState(kRefundsEmpty)
                    : ListView(
                        padding: pagePad(context, top: 8),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Text(
                              '$kRefundsTotal: ${money(all.fold<num>(0, (a, r) => a + numOf(r['amount'])))}',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          for (final r in all) _card(context, r, s.busy),
                          if (s.hasMore || s.moreError)
                            _LoadOlder(s: s, onTap: c.loadOlder, shown: all.length),
                        ],
                      );
              },
            ),
          ),
        ],
      );
    },
  );
}

/// «حمّل الأقدم»: نفس زرار سجل المدفوعات والسجل والطلبات بالظبط (عدد المعروض + الزر + الفشل).
class _LoadOlder extends StatelessWidget {
  const _LoadOlder({required this.s, required this.onTap, required this.shown});
  final RefundsState s;
  final VoidCallback onTap;
  final int shown;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: Column(
      children: [
        if (s.moreError)
          Text(kAuditLoadOlderFailed, style: const TextStyle(fontSize: 12, color: kInkSoft)),
        Text('$kAuditShownRows$shown', style: const TextStyle(fontSize: 11.5, color: kInkMuted)),
        const SizedBox(height: AppSpacing.xs),
        s.loadingMore
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : OutlinedButton(onPressed: onTap, child: const Text(kAuditLoadOlder)),
      ],
    ),
  );
}
