import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/modifiers_repo.dart';

/// حالة شاشة الإضافات: المتاجر، المتجر المختار، البحث، والبيانات.
class ModifiersState extends Equatable {
  const ModifiersState({
    this.future,
    this.restaurants = const [],
    this.rid,
    this.query = '',
    this.busy = false,
  });

  final Future<ModifiersData>? future;
  final List<Map<String, dynamic>> restaurants;
  final String? rid;
  final String query;
  final bool busy;

  ModifiersState copyWith({
    Future<ModifiersData>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? query,
    bool? busy,
    bool clearFuture = false,
  }) =>
      ModifiersState(
        future: clearFuture ? null : (future ?? this.future),
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        query: query ?? this.query,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, query, busy];
}

/// منطق الإضافات: تحميل المتاجر والمجموعات والخيارات، البحث، وكل كتابة.
/// الشاشة بترسم ModifiersState بس.
class ModifiersCubit extends Cubit<ModifiersState> {
  final ModifiersRepo _repo;

  ModifiersCubit({ModifiersRepo? repo})
    : _repo = repo ?? const ApiModifiersRepo(),
      super(const ModifiersState()) {
    _loadRestaurants();
    load();
  }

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
      // المتاجر مش أساس الشاشة؛ اللودر بيورى الفشل لو التحميل نفسه وقع.
    }
  }

  void load() {
    final rid = state.rid;
    if (rid == null) {
      emit(state.copyWith(clearFuture: true));
      return;
    }
    emit(state.copyWith(future: _repo.data(rid)));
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

  Future<(String?, bool)> saveGroup({String? id, required Map<String, dynamic> body}) =>
      _run(() => _repo.saveGroup(id: id, restaurantId: state.rid!, body: body), done: kSaved);

  Future<(String?, bool)> deleteGroup(String id) =>
      _run(() => _repo.deleteGroup(id), done: kDeletedF);

  Future<(String?, bool)> setGroupActive(String id, bool value) =>
      _run(() => _repo.setGroupActive(id, value));

  Future<(String?, bool)> saveOption({
    String? id,
    required String groupId,
    required Map<String, dynamic> body,
  }) =>
      _run(
        () => _repo.saveOption(id: id, restaurantId: state.rid!, groupId: groupId, body: body),
        done: kSaved,
      );

  Future<(String?, bool)> deleteOption(String id) =>
      _run(() => _repo.deleteOption(id), done: kDeletedF);

  Future<(String?, bool)> setOptionActive(String id, bool value) =>
      _run(() => _repo.setOptionActive(id, value));

  /// مجموعات ظاهرة مع البحث: اسم المجموعة، أو اسم خيار جوّاها.
  static List<Map<String, dynamic>> visibleGroups(ModifiersData d, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return d.groups;
    return d.groups
        .where((g) =>
            '${g['name']}'.toLowerCase().contains(q) ||
            d.options.any((o) =>
                o['modifier_group_id'] == g['id'] && '${o['name']}'.toLowerCase().contains(q)))
        .toList();
  }
}
