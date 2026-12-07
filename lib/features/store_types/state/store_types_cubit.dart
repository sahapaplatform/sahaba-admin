import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/store_types_repo.dart';

class StoreTypesState extends Equatable {
  const StoreTypesState({
    this.future,
    this.restCounts = const {},
    this.catCounts = const {},
    this.busy = false,
  });

  final Future<List<Map<String, dynamic>>>? future;

  /// عدد المتاجر والتصنيفات الفرعية لكل تصنيف رئيسي (بيتحمّلوا بعد القايمة).
  final Map<String, int> restCounts;
  final Map<String, int> catCounts;
  final bool busy;

  StoreTypesState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    Map<String, int>? restCounts,
    Map<String, int>? catCounts,
    bool? busy,
  }) => StoreTypesState(
    future: future ?? this.future,
    restCounts: restCounts ?? this.restCounts,
    catCounts: catCounts ?? this.catCounts,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [future, restCounts, catCounts, busy];
}

/// منطق التصنيفات الرئيسية: القايمة، العدادات، التفعيل، والمسح.
class StoreTypesCubit extends Cubit<StoreTypesState> {
  final StoreTypesRepo _repo;

  StoreTypesCubit({StoreTypesRepo? repo})
    : _repo = repo ?? const ApiStoreTypesRepo(),
      super(const StoreTypesState()) {
    load();
  }

  StoreTypesRepo get repo => _repo;

  void load() {
    emit(state.copyWith(future: _repo.list(), busy: false));
    _loadCounts();
  }

  void reload() {
    _repo.clearCache();
    load();
  }

  Future<void> _loadCounts() async {
    try {
      final r = await _repo.restaurantCounts();
      if (!isClosed) emit(state.copyWith(restCounts: r));
    } catch (_) {}
    try {
      final c = await _repo.categoryCounts();
      if (!isClosed) emit(state.copyWith(catCounts: c));
    } catch (_) {}
  }

  /// بيقفل/بيفتح التصنيف للمتاجر. بيرجّع رسالة للمستخدم بدل ما الويدجت تمسك الاستثناء.
  Future<(String, bool)> setActive(Map<String, dynamic> t, bool v) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      await _repo.setActive('${t['id']}', v);
      reload();
      return (v ? kActivated : kDeactivated, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  Future<(String, bool)> remove(Map<String, dynamic> t) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      await _repo.remove('${t['id']}');
      reload();
      return (kDeleted, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// أسماء التصنيفات المفعّلة بترتيب الشاشة — الشرح فوق بيتكتب من البيانات مش ثابت.
  static String activeNames(List<Map<String, dynamic>> list) {
    final on = [
      for (final t in list)
        if (t['is_active'] == true) '${t['name_ar'] ?? t['name_en'] ?? ''}',
    ];
    return on.isEmpty ? kStoreTypesNoneEnabled : on.join(kCommaSeparator);
  }
}
