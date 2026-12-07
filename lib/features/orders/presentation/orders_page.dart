import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/orders_repo.dart';
import '../state/orders_cubit.dart';
import 'blocked_phones.dart';
import 'cancel_reason.dart';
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

  /// إلغاء الطلب: السبب إجبارى (مين اللي غلط) قبل ما الزرار يشتغل.
  /// السيرفر بيرفض الاسترداد من غير سبب (`REFUND_REASON_REQUIRED`)، والقاعدة
  /// إن اللي غلط يتحمله — فالشاشة مش بتسمح بالإلغاء من غير ما تقول مين.
  Future<void> _cancelWithReason(BuildContext context, Map<String, dynamic> o) async {
    final cubit = context.read<OrdersCubit>();
    final note = TextEditingController();
    String? who;
    String? err;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setLocal) => FormDialog(
          title: kCancelOrder,
          cancelLabel: kBack,
          confirmLabel: kCancelOrder,
          onConfirm: () {
            if (who == null) {
              setLocal(() => err = kCancelReasonRequired);
              return;
            }
            Navigator.pop(c, true);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: who,
                isExpanded: true,
                decoration: const InputDecoration(labelText: kCancelReason),
                items: [
                  for (final e in cancelReasons.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => setLocal(() {
                  who = v;
                  err = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: kCancelReasonNote),
              ),
              if (err != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(err!, style: const TextStyle(color: kDanger)),
                ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  kCancelNoRefundNote,
                  style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    final res = await cubit.cancelOrder(o['id'] as String, cancelReasonText(who, note.text));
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
                if (os.isEmpty) return emptyPage(kNoOrders);
                return ListView.separated(
                  padding: pagePad(context),
                  itemCount: os.length + (os.length >= s.limit ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (c, i) {
                    if (i == os.length) {
                      return Center(
                          child: OutlinedButton(
                              onPressed: cubit.loadMore,
                              child: const Text(kLoadMore)));
                    }
                    final o = os[i];
                    return Card(
                      child: ListTile(
                        onTap: () => _open(context, o),
                        title: Wrap(spacing: 10, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          Text('#${o['order_number']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('${o['customer_name'] ?? ''}'),
                          StatusChip('${o['status']}'),
                        ]),
                        subtitle: Text([
                          _rname(s.restaurants, o['restaurant_id'] as String?),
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
