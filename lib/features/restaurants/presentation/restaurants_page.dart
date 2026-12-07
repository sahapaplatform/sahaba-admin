import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../domain/restaurants_data.dart';
import 'restaurant_form.dart';
import 'subscription_form.dart';
import 'hours_form.dart';
import 'store_codes_actions.dart';

part 'restaurants_actions.dart';
part 'restaurants_card.dart';
part 'restaurants_details.dart';

class RestaurantsPage extends StatefulWidget {
  const RestaurantsPage({super.key});
  @override
  State<RestaurantsPage> createState() => _RestaurantsPageState();
}

class _RestaurantsPageState extends State<RestaurantsPage> {
  Future<RestaurantsData>? _f;
  RestaurantsData? _cache;
  bool _showArchived = false;
  String? _typeFilter;
  String _q = '';
  String _status = 'all';
  int _limit = 20;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = () async {
        // الـbundle فيه اللي الشاشة محتاجاه عشان ترسم، والاشتراكات بقت طلب لوحدها (مجموعة مستقلة)
        // عشان تتحمّل عند الحاجة بدل ما تتسحب مع كل فتحة للشاشة.
        final res = await Future.wait([
          Api.i.get('bundle', query: {
            'names': 'governorates,restaurants,plans,areas,items-count,food-categories,restaurant-food-categories,store-types'
          }),
          Api.i.list('subscriptions'),
        ]);
        final b = res[0] as Map;
        final subs = (res[1] as List).cast<Map<String, dynamic>>();
        List<Map<String, dynamic>> l(String k, {bool must = true}) {
          final v = b[k];
          if (v == null) {
            if (must) throw ApiException('network', 0);
            return <Map<String, dynamic>>[];
          }
          final m = v as Map;
          final list = (m['items'] ?? m[k] ?? m['links'] ?? m['governorates'] ?? const []) as List;
          return list.cast<Map<String, dynamic>>();
        }
        final counts = ((b['items-count'] as Map?)?['counts'] as Map?) ?? const {};
        final data = RestaurantsData(l('restaurants'), subs, l('plans'),
            l('governorates'), l('areas'),
            itemCount: {for (final e in counts.entries) '${e.key}': (e.value as num).toInt()},
            foodCats: RestaurantsData.buildFoodCats(
                l('food-categories', must: false), l('restaurant-food-categories', must: false)),
            storeTypes: l('store-types', must: false));
        _cache = data;
        return data;
      }();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(kNavRestaurants, actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: kRefresh),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text(kStoreNew)),
      ]),
      Expanded(
        child: Loader<RestaurantsData>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            var rows = d.restaurants
                .where((r) => _showArchived ? r['archived_at'] != null : r['archived_at'] == null)
                .toList();
            if (_typeFilter != null) {
              rows = rows.where((r) => '${r['store_type_id'] ?? ''}' == _typeFilter).toList();
            }
            if (_q.trim().isNotEmpty) rows = rows.where((r) => storeMatches(r, _q)).toList();
            if (_status != 'all') {
              rows = rows.where((r) {
                final sub = d.subOf(r['id'] as String);
                final e = sub == null ? null : DateTime.tryParse('${sub['ends_at']}');
                final exp = e == null || e.isBefore(DateTime.now());
                if (_status == 'expired') return exp;
                if (_status == 'closed') return r['customer_open'] != true;
                return r['customer_open'] == true;
              }).toList();
            }
            final total = rows.length;
            if (rows.length > _limit) rows = rows.take(_limit).toList();
            final archivedCount = d.restaurants.where((r) => r['archived_at'] != null).length;
            final chip = Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
              SearchBox(
                  hint: kStoreSearchHint,
                  width: 300,
                  onChanged: (v) => setState(() {
                        _q = v;
                        _limit = 20;
                      })),
              SizedBox(
                width: 250,
                child: DropdownButtonFormField<String>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: kStatus, isDense: true, border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text(kAll)),
                    DropdownMenuItem(value: 'open', child: Text(kOpenForCustomer)),
                    DropdownMenuItem(value: 'closed', child: Text(kClosedForCustomer)),
                    DropdownMenuItem(value: 'expired', child: Text(kNoOrExpiredSubscription)),
                  ],
                  onChanged: (v) => setState(() {
                    _status = v ?? 'all';
                    _limit = 20;
                  }),
                ),
              ),
              if (d.storeTypes.length > 1)
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String?>(
                    initialValue: _typeFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: kStoreType, isDense: true, border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text(kAllCategories)),
                      for (final t in d.storeTypes)
                        DropdownMenuItem<String?>(
                            value: '${t['id']}',
                            child: Text('${t['name_ar'] ?? t['name_en'] ?? ''}')),
                    ],
                    onChanged: (v) => setState(() => _typeFilter = v),
                  ),
                ),
              FilterChip(
                label: Text('المحذوفة ($archivedCount)'),
                selected: _showArchived,
                onSelected: (v) => setState(() => _showArchived = v),
              ),
            ]);
            if (rows.isEmpty) {
              return ListView(padding: pagePad(context), children: [
                chip,
                const SizedBox(height: 12),
                emptyState(_showArchived
                    ? kNoDeletedStores
                    : (_typeFilter != null || _q.trim().isNotEmpty || _status != 'all')
                        ? kStoresNoSearchResults
                        : kStoresEmpty),
              ]);
            }
            return ListView.separated(
              padding: pagePad(context),
              itemCount: rows.length + 2,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (c, i) {
                if (i == 0) return chip;
                if (i == rows.length + 1) {
                  return total > rows.length
                      ? Center(
                          child: OutlinedButton(
                              onPressed: () => setState(() => _limit += 20),
                              child: Text('عرض المزيد (${total - rows.length} متجر)')))
                      : const SizedBox();
                }
                final r = rows[i - 1];
                final s = d.subOf(r['id'] as String);
                final end = s == null ? null : DateTime.tryParse('${s['ends_at']}');
                final expired = end == null || end.isBefore(DateTime.now());
                final active = r['is_active'] == true;
                final published = r['is_published'] == true;
                final accepting = r['is_accepting_orders'] == true;
                final archived = r['archived_at'] != null;
                final MaterialColor statusColor = archived || !active
                    ? Colors.red
                    : !published
                        ? Colors.orange
                        : !accepting
                            ? Colors.amber
                            : Colors.green;
                final baseStatus = archived
                    ? kDeletedArchived
                    : !active
                    ? kStopped
                    : !published
                        ? kNotVisibleToCustomers
                        : !accepting
                            ? kClosedForOrders
                            : kOn;
                // محافظة مش متطابقة = سعر التوصيل بيرجع أعلى قيمة (45) بصمت، فلازم تبان
                final govBad = r['gov_unresolved'] == true;
                final statusText = govBad ? '$baseStatus • المحافظة مش متطابقة' : baseStatus;
                return _card(d, r, s, expired, statusText, govBad ? Colors.red : statusColor);
              },
            );
          },
        ),
      ),
    ]),
    );
  }

}

