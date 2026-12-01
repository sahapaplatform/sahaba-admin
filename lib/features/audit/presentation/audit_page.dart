import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class AuditPage extends StatefulWidget {
  const AuditPage({super.key});
  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  Future<List<Map<String, dynamic>>>? _f;

  @override
  void initState() {
    super.initState();
    Api.i.list('restaurants').then((r) {
      if (mounted) setState(() => _rs = r);
    }).catchError((_) {});
    _load();
  }

  void _load() => setState(() => _f = Api.i.list('audit-logs', query: {if (_rid != null) 'restaurant_id': _rid!}));

  String _rname(String? id) {
    for (final r in _rs) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  static const _actor = {
    'platform_admin': 'أدمن',
    'restaurant_app': 'تطبيق المتجر',
    'system': 'النظام',
    'customer': 'العميل',
  };

  static const _verbs = {
    'created': 'إضافة',
    'updated': 'تعديل',
    'deleted': 'حذف',
    'linked': 'ربط',
    'unlinked': 'فك ربط',
    'activated': 'تفعيل',
    'deactivated': 'إيقاف',
    'cancelled': 'إلغاء',
    'canceled': 'إلغاء',
  };

  static const _things = {
    'restaurants': 'متجر',
    'restaurant': 'متجر',
    'store_types': 'تصنيف رئيسي',
    'store_type': 'تصنيف رئيسي',
    'food_categories': 'تصنيف',
    'food_category': 'تصنيف',
    'restaurant_food_category': 'تصنيف لمتجر',
    'coupons': 'كوبون',
    'discounts': 'خصم',
    'plans': 'خطة',
    'subscriptions': 'اشتراك',
    'restaurant_subscription': 'اشتراك',
    'billing_entry': 'حركة حساب',
    'categories': 'قسم منتجات',
    'menu_items': 'منتج',
    'orders': 'طلب',
    'modifier_groups': 'مجموعة إضافات',
    'modifiers': 'إضافة',
  };

  /// "restaurants_created" -> "إضافة متجر". Unknown codes stay as they are.
  String _actionText(String a) {
    final i = a.lastIndexOf('_');
    if (i <= 0) return a;
    final verb = _verbs[a.substring(i + 1)];
    final thing = _things[a.substring(0, i)];
    return verb == null || thing == null ? a : '$verb $thing';
  }

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('سجل العمليات', actions: [
        RestaurantPicker(
            restaurants: _rs,
            value: _rid,
            onChanged: (v) {
              _rid = v;
              _load();
            }),
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh)),
      ]),
      Expanded(
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: _load,
          builder: (ls) => ls.isEmpty
              ? emptyPage('السجل فاضي')
              : ListView.separated(
                  padding: pagePad(context, top: 16),
                  itemCount: ls.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (c, i) {
                    final l = ls[i];
                    return Card(
                      child: ListTile(
                        dense: true,
                        title: Text(_actionText('${l['action']}')),
                        subtitle: Text([
                          dt(l['created_at']),
                          _actor['${l['actor_type']}'] ?? '${l['actor_type']}',
                          _rname(l['restaurant_id'] as String?),
                        ].where((e) => e.isNotEmpty).join('  •  ')),
                      ),
                    );
                  },
                ),
        ),
      ),
    ]),
    );
  }
}
