// Data bundle for the restaurants feature: restaurants, subscriptions, plans and places.

class RestaurantsData {
  final List<Map<String, dynamic>> restaurants, subs, plans, governorates, districts, areas;
  RestaurantsData(this.restaurants, this.subs, this.plans, this.governorates, this.districts, this.areas);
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

