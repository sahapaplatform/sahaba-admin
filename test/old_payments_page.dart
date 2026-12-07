// نسخة من شاشة سجل المدفوعات قبل إضافة المراجعة والاسترداد (٧ ديسمبر ٢٠٢٦) — عشان صورة «قبل».
// التغيير الوحيد: رد الـAPI بقى object فيه review_count، فالـLoader بقى بياخد
// PaymentsPayload ويقرا منه rows — الشكل نفسه ما اتغيرش.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/payments/domain/payments_repo.dart';
import 'package:sahaba_admin/features/payments/state/payments_cubit.dart';

/// سجل المدفوعات: كل عملية دفع على مستوى المنصة مع فلتر متجر وفلتر حالة.
/// الويدجت بيرسم PaymentsState بس، والنداءات كلها فى PaymentsCubit.
class OldPaymentsPage extends StatelessWidget {
  /// embedded = بتتعرض جوه صفحة التقارير الواحدة (من غير هيدر مكرر).
  final bool embedded;

  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final PaymentsRepo? repo;
  const OldPaymentsPage({super.key, this.embedded = false, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => PaymentsCubit(repo: repo),
        child: _OldPaymentsView(embedded: embedded),
      );
}

const _st = {'paid': kPaySuccess, 'failed': kPayFailed, 'pending': kPayPending, 'refunded': kPayRefunded};

String _rname(List<Map<String, dynamic>> rs, String? id) {
  for (final r in rs) {
    if (r['id'] == id) return '${r['name']}';
  }
  return '';
}

/// أسباب فشل الدفع الشائعة بالعربي بدل الرموز الإنجليزية الخام من بوابة الدفع.
String _failAr(String r) => const {
      'customer_cancelled': kPayCustomerCancelled,
      'expired': kPayTimeout,
      'method_switched': kPayCustomerChangedMethod,
    }[r] ??
    r;

Widget _statusPill(String s) {
  final col = s == 'paid'
      ? Colors.green.shade700
      : s == 'failed'
          ? Colors.red.shade700
          : s == 'refunded'
              ? Colors.blueGrey
              : Colors.orange.shade800;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: col.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8)),
    child: Text(_st[s] ?? s, style: TextStyle(color: col, fontSize: 12, fontWeight: FontWeight.w700)),
  );
}

class _OldPaymentsView extends StatelessWidget {
  final bool embedded;
  const _OldPaymentsView({required this.embedded});

  @override
  Widget build(BuildContext context) => BlocBuilder<PaymentsCubit, PaymentsState>(
        builder: (context, s) {
          final c = context.read<PaymentsCubit>();
          return PullToRefresh(
            onRefresh: c.reload,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (embedded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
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
                    final ps = payload.rows;
                    final filtered =
                        s.statusFilter == 'all' ? ps : ps.where((p) => '${p['status']}' == s.statusFilter).toList();
                    return ListView(padding: pagePad(context, top: 16), children: [
                      DSection(kPaymentsLog, Icons.account_balance_wallet_outlined, [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Wrap(spacing: 8, children: [
                            ChoiceChip(
                                label: const Text(kAll),
                                selected: s.statusFilter == 'all',
                                onSelected: (_) => c.setFilter('all')),
                            for (final e in _st.entries)
                              ChoiceChip(
                                  label: Text(e.value),
                                  selected: s.statusFilter == e.key,
                                  onSelected: (_) => c.setFilter(e.key)),
                          ]),
                        ),
                        if (filtered.isEmpty)
                          emptyState(s.statusFilter == 'all' ? kPayEmpty : kPayEmptyStatus)
                        else
                          for (final p in filtered)
                            Card(
                              child: ListTile(
                                title: Text(
                                    'طلب #${p['order_number_snapshot']}  •  ${_rname(s.restaurants, p['restaurant_id'] as String?)}'),
                                subtitle: Text([
                                  dt(p['created_at']),
                                  payMethodAr['${p['payment_method']}'] ?? '${p['payment_method']}',
                                  if (p['failure_reason'] != null) _failAr('${p['failure_reason']}'),
                                ].join('  •  ')),
                                trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(money(p['amount']), style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      _statusPill('${p['status']}'),
                                    ]),
                              ),
                            ),
                      ], hint: kPayStatusesTip),
                    ]);
                  },
                ),
              ),
            ]),
          );
        },
      );
}
