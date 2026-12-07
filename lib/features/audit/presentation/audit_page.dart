import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/audit_repo.dart';
import '../state/audit_cubit.dart';

/// سجل العمليات على المنصة: مين عمل إيه وامتى، مع فلتر متجر.
/// الشاشة بترسم AuditState بس، والنداءات كلها فى AuditCubit.
class AuditPage extends StatelessWidget {
  /// بيتسجّل بـgetIt فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final AuditRepo? repo;
  const AuditPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => AuditCubit(repo: repo),
        child: const _AuditView(),
      );
}

String _rname(List<Map<String, dynamic>> rs, String? id) {
  for (final r in rs) {
    if (r['id'] == id) return '${r['name']}';
  }
  return '';
}

const _actor = {
  'platform_admin': kAuditActorAdmin,
  'restaurant_app': kAuditEntityStoreApp,
  'system': kAuditActorSystem,
  'customer': kAuditActorCustomer,
};

const _verbs = {
  'created': kAdd,
  'updated': kEdit,
  'deleted': kDelete,
  'linked': kAuditActionLink,
  'unlinked': kAuditActionUnlink,
  'activated': kAuditActionActivate,
  'deactivated': kAuditActionStop,
  'cancelled': kAuditActionCancel,
  'canceled': kAuditActionCancel,
};

const _things = {
  'restaurants': kAuditEntityStore,
  'restaurant': kAuditEntityStore,
  'store_types': kAuditEntityStoreType,
  'store_type': kAuditEntityStoreType,
  'food_categories': kAuditEntityCategory,
  'food_category': kAuditEntityCategory,
  'restaurant_food_category': kAuditEntityStoreCategory,
  'coupons': kAuditEntityCoupon,
  'discounts': kAuditEntityDiscount,
  'plans': kAuditEntityPlan,
  'subscriptions': kAuditEntitySubscription,
  'restaurant_subscription': kAuditEntitySubscription,
  'billing_entry': kAuditEntityLedger,
  'categories': kAuditEntityProductCategory,
  'menu_items': kAuditEntityProduct,
  'orders': kAuditEntityOrder,
  'modifier_groups': kAuditEntityModifierGroup,
  'modifiers': kAdd,
};

/// "restaurants_created" -> "إضافة متجر". Unknown codes stay as they are.
String _actionText(String a) {
  final i = a.lastIndexOf('_');
  if (i <= 0) return a;
  final verb = _verbs[a.substring(i + 1)];
  final thing = _things[a.substring(0, i)];
  return verb == null || thing == null ? a : '$verb $thing';
}

class _AuditView extends StatelessWidget {
  const _AuditView();
  @override
  Widget build(BuildContext context) => BlocBuilder<AuditCubit, AuditState>(
        builder: (context, s) {
          final c = context.read<AuditCubit>();
          return PullToRefresh(
            onRefresh: c.reload,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PageHeader(kNavAudit, actions: [
                RestaurantPicker(restaurants: s.restaurants, value: s.rid, onChanged: c.setRestaurant),
                IconButton(onPressed: c.reload, icon: const Icon(Icons.refresh)),
              ]),
              Expanded(
                child: Loader<List<Map<String, dynamic>>>(
                  future: s.future,
                  onRetry: c.load,
                  builder: (ls) => ls.isEmpty
                      ? emptyPage(kAuditEmpty)
                      : ListView.separated(
                          padding: pagePad(context, top: 16),
                          itemCount: ls.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (c, i) {
                            final l = ls[i];
                            return Card(
                              child: ListTile(
                                dense: true,
                                title: Text(_actionText('${l['action']}')),
                                subtitle: Text([
                                  dt(l['created_at']),
                                  _actor['${l['actor_type']}'] ?? '${l['actor_type']}',
                                  _rname(s.restaurants, l['restaurant_id'] as String?),
                                ].where((e) => e.isNotEmpty).join('  •  ')),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ]),
          );
        },
      );
}
