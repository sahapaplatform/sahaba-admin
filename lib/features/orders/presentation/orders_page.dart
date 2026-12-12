import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/orders_repo.dart';
import '../state/orders_cubit.dart';
import 'blocked_phones.dart';
import 'cancel_order_dialog.dart';
import 'order_dialog.dart';

/// الطلبات: القايمة مع فلاتر المتجر والحالة، وتحديث صامت كل ٣٠ ثانية.
/// الشاشة بترسم OrdersState بس، والنداءات كلها فى OrdersCubit.
class OrdersPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final OrdersRepo? repo;

  /// الاختبارات بتقفله عشان التايمر ما يفضلش شغال.
  final bool autoRefresh;
  const OrdersPage({super.key, this.repo, this.autoRefresh = true});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => OrdersCubit(repo: repo, autoRefresh: autoRefresh),
        child: const _OrdersView(),
      );
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  String _rname(List<Map<String, dynamic>> rs, String? id) {
    for (final r in rs) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  Future<void> _open(BuildContext context, Map<String, dynamic> o) async {
    final cubit = context.read<OrdersCubit>();
    final r = await showDialog<dynamic>(context: context, builder: (_) => OrderDialog(o));
    // modal واحد في المرة: الطلب بيتقفل الأول، وبعدين نسأل عن سبب الإلغاء
    if (r == 'cancel-request') {
      if (!context.mounted) return;
      await _cancelWithReason(context, o);
    } else if (r == true) {
      cubit.load();
    }
  }

  /// إلغاء الطلب: السبب إجبارى — الحوار نفسه في [showCancelOrderDialog].
  Future<void> _cancelWithReason(BuildContext context, Map<String, dynamic> o) async {
    final cubit = context.read<OrdersCubit>();
    final reason = await showCancelOrderDialog(context);
    if (reason == null) return;
    final res = await cubit.cancelOrder(o['id'] as String, reason);
    if (context.mounted) toast(context, res.$1, error: res.$2);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    return PullToRefresh(
      onRefresh: cubit.reload,
      child: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, s) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(kNavOrders, actions: [
            IconButton(
                onPressed: () => showDialog(
                    context: context,
                    builder: (_) =>
                        BlockedPhonesDialog(restaurants: s.restaurants, restaurantId: s.rid)),
                icon: const Icon(Icons.block),
                tooltip: blockedPhonesTitle),
            IconButton(onPressed: cubit.load, icon: const Icon(Icons.refresh), tooltip: kRefresh),
          ]),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xs),
            child: Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              RestaurantPicker(
                  restaurants: s.restaurants,
                  value: s.rid,
                  onChanged: cubit.setRestaurant),
              SizedBox(
                width: AppSizes.media,
                child: DropdownButtonFormField<String?>(
                  initialValue: s.status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: kStatus, isDense: true, border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text(kAllStatuses)),
                    for (final st in orderStatuses) DropdownMenuItem<String?>(value: st, child: Text(statusAr[st]!)),
                  ],
                  onChanged: cubit.setStatus,
                ),
              ),
            ]),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Loader<List<Map<String, dynamic>>>(
              future: s.future,
              onRetry: cubit.load,
              builder: (os) {
                final all = [...os, ...s.older];
                if (all.isEmpty) return emptyPage(kNoOrders);
                return ListView.separated(
                  padding: pagePad(context),
                  itemCount: all.length + (s.hasMore || s.moreError ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (c, i) {
                    if (i == all.length) {
                      return _LoadOlder(s: s, onTap: cubit.loadOlder, shown: all.length);
                    }
                    final o = all[i];
                    return Card(
                      child: ListTile(
                        onTap: () => _open(context, o),
                        title: Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          Text('#${o['order_number']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('${o['customer_name'] ?? ''}'),
                          StatusChip('${o['status']}'),
                          // الدفعة بتترد والطلب لسه على حاله — لازم يبان مش «ملغي».
                          if ('${o['payment_status']}' == 'refund_pending')
                            StatusChip('refund_pending'),
                        ]),
                        subtitle: Text([
                          _rname(s.restaurants, o['restaurant_id'] as String?),
                          // نفس الحقل اللي شاشة التفاصيل بتقراه (`governorate_name_snapshot`،
                          // snapshot وقت الطلب). الفاضى = طلب قديم قبل الترحيل، وبيبان «—»
                          // بدل النص الطويل اللي بيكسر سطر القايمة.
                          o['governorate_name_snapshot'] ?? kEmptyDash,
                          dt(o['created_at']),
                          o['order_type'] == 'delivery' ? kDeliveryType : kPickup,
                          payMethodAr['${o['payment_method']}'] ?? '${o['payment_method']}',
                        ].where((e) => e.isNotEmpty).join('  •  ')),
                        trailing: Text(money(o['total']), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

/// «حمّل الأقدم»: نفس زرار شاشة السجل بالظبط (عدد المعروض + الزر + الفشل).
class _LoadOlder extends StatelessWidget {
  const _LoadOlder({required this.s, required this.onTap, required this.shown});
  final OrdersState s;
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
