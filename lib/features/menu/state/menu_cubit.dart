import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/menu_repo.dart';

/// حالة شاشة المنيو: المتاجر، المتجر المختار، البحث، والبيانات نفسها.
class MenuState extends Equatable {
  const MenuState({
    this.future,
    this.restaurants = const [],
    this.rid,
    this.query = '',
    this.data,
    this.busy = false,
  });

  /// الطلب الجارى اللى الشاشة بترسم نتيجته (Loader).
  final Future<MenuData>? future;

  /// المتاجر لاختيار المتجر اللى بيتعرض منيوه.
  final List<Map<String, dynamic>> restaurants;

  /// المتجر المختار (null = لسه مفيش اختيار).
  final String? rid;
  final String query;

  /// آخر بيانات وصلت — حوار تعديل الصنف بيحتاج مجموعات الإضافات منها.
  final MenuData? data;
  final bool busy;

  MenuState copyWith({
    Future<MenuData>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? query,
    MenuData? data,
    bool? busy,
    bool clearFuture = false,
  }) =>
      MenuState(
        future: clearFuture ? null : (future ?? this.future),
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        query: query ?? this.query,
        data: data ?? this.data,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, query, data, busy];
}

/// منطق المنيو: تحميل المتاجر، اختيار المتجر، البحث، وكل كتابة على الأقسام
/// والأصناف والأحجام. الشاشة بترسم MenuState بس.
class MenuCubit extends Cubit<MenuState> {
  final MenuRepo _repo;

  MenuCubit({MenuRepo? repo})
    : _repo = repo ?? const ApiMenuRepo(),
      super(const MenuState()) {
    _loadRestaurants();
    load();
  }

  MenuRepo get repo => _repo;

  Future<void> _loadRestaurants() async {
    try {
      final r = await _repo.restaurants();
      if (isClosed) return;
      emit(state.copyWith(
        restaurants: r,
        rid: state.rid ?? (r.isEmpty ? null : r.first['id'] as String),
      ));
      if (state.rid != null && state.future == null) load();
    } catch (_) {
      // المتاجر مش أساس الشاشة: لو فشلت، المتجر المختار بيفضل زى ما هو
      // والشاشة بتورى رسالة التحميل العادية.
    }
  }

  void load() {
    final rid = state.rid;
    if (rid == null) {
      emit(state.copyWith(clearFuture: true));
      return;
    }
    emit(state.copyWith(
      future: _repo.menu(rid).then((d) {
        if (!isClosed) emit(state.copyWith(data: d));
        return d;
      }),
    ));
  }

  void setRestaurant(String? rid) {
    emit(rid == null ? state.copyWith(clearRid: true) : state.copyWith(rid: rid));
    load();
  }

  void setQuery(String v) => emit(state.copyWith(query: v));

  /// Pull-to-refresh: بيمسح الكاش عشان الشاشة تجيب الداتا من جديد، ويستنى النتيجة.
  Future<void> reload() async {
    _repo.clearCache();
    load();
    try {
      await state.future;
    } catch (_) {}
  }

  void refresh() {
    _repo.clearCache();
    load();
  }

  /// (رسالة، فيه خطأ؟) — الشاشة هى اللى بتطلّع التوست.
  Future<(String?, bool)> _run(Future<void> Function() op, {String? done}) async {
    emit(state.copyWith(busy: true));
    try {
      await op();
      load();
      return (done, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  // ---------- categories ----------
  Future<(String?, bool)> saveCategory({
    String? id,
    required Map<String, dynamic> body,
  }) =>
      _run(
        () => _repo.saveCategory(id: id, restaurantId: state.rid!, body: body),
        done: kSaved,
      );

  Future<(String?, bool)> deleteCategory(String id) =>
      _run(() => _repo.deleteCategory(id), done: kDeleted);

  // ---------- items ----------
  Future<(String?, bool)> saveItem({
    String? id,
    required String categoryId,
    required Map<String, dynamic> body,
    Set<String> link = const {},
    Set<String> unlink = const {},
  }) =>
      _run(() async {
        await _repo.saveItem(
          id: id,
          restaurantId: state.rid!,
          categoryId: categoryId,
          body: body,
        );
        // روابط مجموعات الإضافات بتتظبط بعد حفظ الصنف، زى الأول بالظبط.
        if (id == null) return;
        for (final g in link) {
          await _repo.linkGroup(id, g);
        }
        for (final g in unlink) {
          await _repo.unlinkGroup(id, g);
        }
      }, done: kSaved);

  Future<(String?, bool)> deleteItem(String id) =>
      _run(() => _repo.deleteItem(id), done: kDeleted);

  Future<(String?, bool)> setItemAvailable(String id, bool value) =>
      _run(() => _repo.setItemAvailable(id, value));

  // ---------- variants ----------
  Future<(String?, bool)> saveVariant({
    String? id,
    required String itemId,
    required Map<String, dynamic> body,
  }) =>
      _run(
        () => _repo.saveVariant(
          id: id,
          restaurantId: state.rid!,
          itemId: itemId,
          body: body,
        ),
        done: kSaved,
      );

  Future<(String?, bool)> deleteVariant(String id) =>
      _run(() => _repo.deleteVariant(id), done: kDeleted);

  Future<(String?, bool)> setVariantAvailable(String id, bool value) =>
      _run(() => _repo.setVariantAvailable(id, value));

  /// مجموعات الإضافات المربوطة بصنف — للقراءة بس، مش بتغيّر الحالة.
  Future<Set<String>> itemGroupLinks(String itemId) => _repo.itemGroupLinks(itemId);

  // ---------- البحث (فلتر الشاشة) ----------
  static bool _hit(String q, String name) => name.toLowerCase().contains(q);

  /// الأقسام الظاهرة مع البحث: اسم القسم، أو اسم صنف جوّاه.
  static List<Map<String, dynamic>> visibleCats(MenuData d, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return d.cats;
    return d.cats
        .where((c) =>
            _hit(q, '${c['name']}') ||
            d.items.any((i) => i['category_id'] == c['id'] && _hit(q, '${i['name']}')))
        .toList();
  }

  /// أصناف قسم مع البحث: البحث بيطابق اسم القسم كمان، فيظهر كل أصنافه.
  static List<Map<String, dynamic>> visibleItems(
    MenuData d,
    Map<String, dynamic> cat,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    return d.items
        .where((i) =>
            i['category_id'] == cat['id'] &&
            (q.isEmpty || _hit(q, '${cat['name']}') || _hit(q, '${i['name']}')))
        .toList();
  }
}
