import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../domain/restaurants_data.dart';
import 'restaurant_form.dart';
import 'subscription_form.dart';
import 'hours_form.dart';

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

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = () async {
        final r = await Future.wait<dynamic>([
          Api.i.get('governorates'),
          Api.i.list('restaurants'),
          Api.i.list('subscriptions'),
          Api.i.list('plans'),
          Api.i.list('areas'),
          Api.i.list('zones'),
          Api.i.list('items'),
          Api.i.list('food-categories').catchError((_) => <Map<String, dynamic>>[]),
          Api.i.get('restaurant-food-categories').catchError((_) => <String, dynamic>{'links': []}),
          Api.i.list('store-types').catchError((_) => <Map<String, dynamic>>[]),
        ]);
        List<Map<String, dynamic>> l(int i) => (r[i] as List).cast<Map<String, dynamic>>();
        final data = RestaurantsData(l(1), l(2), l(3),
            ((r[0] as Map)['governorates'] as List).cast<Map<String, dynamic>>(), l(4),
            zoneCount: RestaurantsData.countBy(l(5), activeOnly: true), itemCount: RestaurantsData.countBy(l(6)),
            foodCats: RestaurantsData.buildFoodCats(
                l(7), (((r[8] as Map)['links'] as List?) ?? const []).cast<Map<String, dynamic>>()),
            storeTypes: l(9));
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
      PageHeader('المطاعم', actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add), label: const Text('مطعم جديد')),
      ]),
      Expanded(
        child: Loader<RestaurantsData>(
          future: _f,
          onRetry: _load,
          builder: (d) {
            final rows = d.restaurants
                .where((r) => _showArchived ? r['archived_at'] != null : r['archived_at'] == null)
                .toList();
            final archivedCount = d.restaurants.where((r) => r['archived_at'] != null).length;
            final chip = Row(mainAxisSize: MainAxisSize.min, children: [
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
                emptyState(_showArchived ? 'مفيش مطاعم محذوفة' : 'مفيش مطاعم'),
              ]);
            }
            return ListView.separated(
              padding: pagePad(context),
              itemCount: rows.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (c, i) {
                if (i == 0) return chip;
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
                final statusText = archived
                    ? 'محذوف (مؤرشف)'
                    : !active
                    ? 'متوقف'
                    : !published
                        ? 'مش ظاهر للعملاء'
                        : !accepting
                            ? 'مقفول للطلبات'
                            : 'شغال';
                return _card(d, r, s, expired, statusText, statusColor);
              },
            );
          },
        ),
      ),
    ]),
    );
  }

}

