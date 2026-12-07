import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/store_search.dart';

// ===================== التصنيفات الفرعية =====================
// كل حالة الشاشة فى FoodCategoriesState: التصنيفات، أنواع المتاجر، المتاجر،
// روابط التصنيف بالمتاجر، فلتر النوع والبحث. الفلترة والنداءات للسيرفر هنا،
// والشاشة بترسم وبتفتح حوار الإضافة/التعديل بس.

class FoodCategoriesState extends Equatable {
  const FoodCategoriesState({
    this.future,
    this.list = const [],
    this.types = const [],
    this.rs = const [],
    this.links = const [],
    this.counts = const {},
    this.prices = const {},
    this.typeFilter,
    this.q = '',
  });

  final Future<List<Map<String, dynamic>>>? future;
  final List<Map<String, dynamic>> list;
  final List<Map<String, dynamic>> types;
  final List<Map<String, dynamic>> rs;
  final List<Map<String, dynamic>> links;

  /// عدد المتاجر المربوطة بكل تصنيف.
  final Map<String, int> counts;

  /// أسعار الإعلانات من `GET admin/ads/prices` (سعر كل تصنيف + سعر كل التصنيفات).
  final Map<String, dynamic> prices;
  final String? typeFilter;
  final String q;

  FoodCategoriesState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? list,
    List<Map<String, dynamic>>? types,
    List<Map<String, dynamic>>? rs,
    List<Map<String, dynamic>>? links,
    Map<String, int>? counts,
    Map<String, dynamic>? prices,
    String? typeFilter,
    bool clearTypeFilter = false,
    String? q,
  }) =>
      FoodCategoriesState(
        future: future ?? this.future,
        list: list ?? this.list,
        types: types ?? this.types,
        rs: rs ?? this.rs,
        links: links ?? this.links,
        counts: counts ?? this.counts,
        prices: prices ?? this.prices,
        typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
        q: q ?? this.q,
      );

  @override
  List<Object?> get props => [future, list, types, rs, links, counts, prices, typeFilter, q];
}

class FoodCategoriesCubit extends Cubit<FoodCategoriesState> {
  FoodCategoriesCubit() : super(const FoodCategoriesState()) {
    load();
  }

  Future<List<Map<String, dynamic>>> load({bool clearCache = false}) {
    if (clearCache) Api.i.clearCache();
    final f = Api.i.list('food-categories');
    emit(state.copyWith(future: f));
    f.then((l) {
      if (!isClosed) emit(state.copyWith(list: l));
    }).catchError((_) {});
    _loadLinks();
    _loadRestaurants();
    _loadTypes();
    _loadAdsPrices();
    return f;
  }

  /// أسعار الإعلانات: الأرقام تيجى من السيرفر زى ما هى، مفيش سعر مكتوب فى الكود.
  void _loadAdsPrices() => Api.i.get('ads/prices').then((j) {
        if (isClosed || j is! Map) return;
        emit(state.copyWith(prices: j.cast<String, dynamic>()));
      }).catchError((_) {});

  /// سعر اليوم الخاص بالتصنيف. `null` = مفيش سعر خاص، بيرجع للسعر العام.
  ///
  /// مش بنستخدم `effective_price` هنا: ده سعر محسوب بيرجع لسعر المنصة لما
  /// التصنيف مالوش سعر، فكان بيعرض ٤٠ ج.م كأنه سعر التصنيف (خطأ أحمد 15:47).
  num? categoryAdsPrice(String id) {
    final l = state.prices['categories'];
    if (l is List) {
      for (final c in l) {
        if (c is Map && '${c['id']}' == id) {
          final v = c['daily_price'];
          return v == null ? null : numOf(v);
        }
      }
    }
    return null;
  }

  /// سعر حملة «كل التصنيفات» (من إعدادات المنصة).
  num? allAdsPrice() {
    final v = state.prices['all_daily_price'];
    return v == null ? null : numOf(v);
  }

  void _loadLinks() => Api.i.get('restaurant-food-categories').then((j) {
        if (isClosed) return;
        final links = ((j as Map)['links'] as List).cast<Map<String, dynamic>>();
        final m = <String, int>{};
        for (final l in links) {
          final k = '${l['category_id']}';
          m[k] = (m[k] ?? 0) + 1;
        }
        emit(state.copyWith(links: links, counts: m));
      }).catchError((_) {});

  void _loadRestaurants() => Api.i.list('restaurants').then((rs) {
        if (!isClosed) emit(state.copyWith(rs: rs));
      }).catchError((_) {});

  void _loadTypes() => Api.i.list('store-types').then((ts) {
        if (!isClosed) emit(state.copyWith(types: ts));
      }).catchError((_) {});

  void setQuery(String v) => emit(state.copyWith(q: v));

  void setType(String? v) =>
      emit(v == null ? state.copyWith(clearTypeFilter: true) : state.copyWith(typeFilter: v));

  /// اسم نوع المتجر اللي التصنيف تابع له (زي "مطاعم").
  String typeName(Map<String, dynamic> c) {
    final id = '${c['store_type_id'] ?? ''}';
    for (final t in state.types) {
      if ('${t['id']}' == id) return '${t['name_ar'] ?? t['name_en'] ?? ''}';
    }
    return '';
  }

  /// التصنيفات المعروضة بعد فلتر النوع والبحث (بما فيهم تصنيفات المتاجر المطابقة للبحث).
  List<Map<String, dynamic>> shown() {
    final qq = state.q.trim().toLowerCase();
    final storeIds = {
      for (final r in state.rs)
        if (qq.isNotEmpty && storeMatches(r, state.q)) '${r['id']}'
    };
    final linked = {
      for (final l in state.links)
        if (storeIds.contains('${l['restaurant_id']}')) '${l['category_id']}'
    };
    return state.list
        .where((c) => state.typeFilter == null || '${c['store_type_id'] ?? ''}' == state.typeFilter)
        .where((c) =>
            qq.isEmpty ||
            linked.contains('${c['id']}') ||
            '${c['label']} ${c['name_ar'] ?? ''} ${c['name_en'] ?? ''}'.toLowerCase().contains(qq))
        .toList();
  }

  Future<void> setActive(String id, bool v) =>
      Api.i.update('food-categories', id, {'is_active': v});

  Future<void> create(Map<String, dynamic> body) => Api.i.create('food-categories', body);

  Future<void> update(String id, Map<String, dynamic> body) =>
      Api.i.update('food-categories', id, body);

  Future<void> remove(String id) => Api.i.remove('food-categories', id);

  Future<String> uploadImage(String ext, List<int> bytes) => Api.i.uploadCategoryImage(ext, bytes);
}
