import '../../../core/constants/app_strings.dart';

// Data bundle for the restaurants feature: restaurants, subscriptions, plans and places.

class RestaurantsData {
  final List<Map<String, dynamic>> restaurants,
      subs,
      plans,
      governorates,
      areas;
  final Map<String, int> itemCount;

  /// التصنيفات المختارة لكل متجر (id المتجر -> أسماء التصنيفات بالترتيب).
  final Map<String, List<String>> foodCats;

  /// أنواع المتاجر (id -> اسم) لعرض نوع كل متجر.
  final List<Map<String, dynamic>> storeTypes;

  /// أقسام الـbundle اللي السيرفر قال إنها فشلت (`__errors`) — الشاشة بتقول
  /// «قسم مش محمّل» بدل ما تفترض إن القسم فاضي.
  final List<String> missing;
  RestaurantsData(
    this.restaurants,
    this.subs,
    this.plans,
    this.governorates,
    this.areas, {
    this.itemCount = const {},
    this.foodCats = const {},
    this.storeTypes = const [],
    this.missing = const [],
  });

  /// نسخة بأعمدة اتغيّرت بعد التحميل الأول (الاشتراكات بتيجي بعد ما الشاشة ترسم).
  RestaurantsData copyWith({List<Map<String, dynamic>>? subs}) => RestaurantsData(
    restaurants,
    subs ?? this.subs,
    plans,
    governorates,
    areas,
    itemCount: itemCount,
    foodCats: foodCats,
    storeTypes: storeTypes,
    missing: missing,
  );

  /// أسماء التصنيفات المربوطة بالمتجر (فاضية لو لسه مختارش).
  List<String> catsOf(Map<String, dynamic> r) =>
      foodCats['${r['id']}'] ?? const [];

  /// اسم نوع المتجر (زي \"متاجر\") أو null لو مش محدد.
  String? typeNameOf(Map<String, dynamic> r) {
    final id = '${r['store_type_id'] ?? ''}';
    if (id.isEmpty) return null;
    for (final t in storeTypes) {
      if ('${t['id']}' == id) return '${t['name_ar'] ?? t['name_en'] ?? ''}';
    }
    return null;
  }

  /// بيبني الخريطة من قايمة التصنيفات وروابط المتاجر (restaurant-food-categories).
  static Map<String, List<String>> buildFoodCats(
    List<Map<String, dynamic>> cats,
    List<Map<String, dynamic>> links,
  ) {
    final names = <String, String>{};
    final order = <String, int>{};
    for (final c in cats) {
      names['${c['id']}'] = '${c['name_ar'] ?? c['name_en'] ?? c['label']}';
      order['${c['id']}'] = (c['sort_order'] as num?)?.toInt() ?? 0;
    }
    final byRest = <String, List<String>>{};
    for (final l in links) {
      final cid = '${l['category_id']}';
      if (!names.containsKey(cid)) continue;
      byRest.putIfAbsent('${l['restaurant_id']}', () => []).add(cid);
    }
    return {
      for (final e in byRest.entries)
        e.key: (e.value..sort((a, b) => order[a]!.compareTo(order[b]!)))
            .map((id) => names[id]!)
            .toList(),
    };
  }

  static Map<String, int> countBy(
    List<Map<String, dynamic>> rows, {
    bool activeOnly = false,
  }) {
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
      if (r['lat'] == null || r['lng'] == null) kNoMapPin,
      if ((itemCount[id] ?? 0) == 0) kNoItemsYet,
    ];
  }

  String placeText(Map<String, dynamic>? r, String k) {
    if (r == null) return '';
    final t = '${r['${k}_text'] ?? ''}'.trim();
    if (t.isNotEmpty) return t;
    final list = k == 'governorate' ? governorates : areas;
    final m = list.where((x) => x['id'] == r['${k}_id']);
    return m.isEmpty ? '' : '${m.first['name_ar']}';
  }

  String place(Map<String, dynamic> r) => [
    placeText(r, 'governorate'),
    placeText(r, 'area'),
  ].where((x) => x.isNotEmpty).join(' · ');
  /// اشتراك المتجر الحالي: الصف النشط الأول، وبعده الأحدث انتهاءً.
  /// قبل كده كان بياخد الأحدث ends_at بس، فاشتراك ملغي متجدد متأخر كان
  /// بيغلب الصف النشط، والشاشة تعرض عمولة 0% (الملغي) بدل 5% (النشط).
  Map<String, dynamic>? subOf(String rid) {
    Map<String, dynamic>? best;
    bool better(Map<String, dynamic> a, Map<String, dynamic>? b) {
      if (b == null) return true;
      final aLive = a['status'] == 'active';
      final bLive = b['status'] == 'active';
      if (aLive != bLive) return aLive;
      return (DateTime.tryParse('${a['ends_at']}') ?? DateTime(2000)).isAfter(
        DateTime.tryParse('${b['ends_at']}') ?? DateTime(2000),
      );
    }

    for (final s in subs) {
      if (s['restaurant_id'] != rid) continue;
      if (better(s, best)) best = s;
    }
    return best;
  }
}
