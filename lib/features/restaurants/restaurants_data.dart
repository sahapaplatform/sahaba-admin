// Data bundle for the restaurants feature: restaurants, subscriptions, plans and places.

class RestaurantsData {
  final List<Map<String, dynamic>> restaurants, subs, plans, governorates, districts, areas;
  final Map<String, int> zoneCount, itemCount;
  RestaurantsData(this.restaurants, this.subs, this.plans, this.governorates, this.districts, this.areas,
      {this.zoneCount = const {}, this.itemCount = const {}});
  static Map<String, int> countBy(List<Map<String, dynamic>> rows, {bool activeOnly = false}) {
    final m = <String, int>{};
    for (final x in rows) {
      if (activeOnly && x['is_active'] == false) continue;
      final id = '${x['restaurant_id']}';
      m[id] = (m[id] ?? 0) + 1;
    }
    return m;
  }

  /// Warning texts for a restaurant (empty when fine).
  List<String> warnings(Map<String, dynamic> r) {
    final id = r['id'] as String;
    return [
      if ((zoneCount[id] ?? 0) == 0) 'مفيش مناطق توصيل',
      if ((itemCount[id] ?? 0) == 0) 'مفيش أصناف في المنيو',
    ];
  }

  String placeText(Map<String, dynamic>? r, String k) {
    if (r == null) return '';
    final t = '${r['${k}_text'] ?? ''}'.trim();
    if (t.isNotEmpty) return t;
    final list = k == 'governorate' ? governorates : (k == 'district' ? districts : areas);
    final m = list.where((x) => x['id'] == r['${k}_id']);
    return m.isEmpty ? '' : '${m.first['name_ar']}';
  }

  String place(Map<String, dynamic> r) =>
      [placeText(r, 'governorate'), placeText(r, 'district'), placeText(r, 'area')].where((x) => x.isNotEmpty).join(' · ');
  Map<String, dynamic>? subOf(String rid) {
    Map<String, dynamic>? best;
    for (final s in subs) {
      if (s['restaurant_id'] != rid) continue;
      if (best == null ||
          (DateTime.tryParse('${s['ends_at']}') ?? DateTime(2000))
              .isAfter(DateTime.tryParse('${best['ends_at']}') ?? DateTime(2000))) {
        best = s;
      }
    }
    return best;
  }
}

