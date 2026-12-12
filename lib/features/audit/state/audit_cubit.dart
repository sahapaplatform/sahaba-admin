import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/audit_repo.dart';

class AuditState extends Equatable {
  const AuditState({
    required this.future,
    this.restaurants = const [],
    this.rid,
    this.older = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.moreError = false,
  });

  final Future<List<Map<String, dynamic>>> future;
  final List<Map<String, dynamic>> restaurants;

  /// فلتر المتجر (null = الكل).
  final String? rid;

  /// الصفوف الأقدم اللي اتحمّلت بزر «حمّل الأقدم» (بعد صفحة التحميل الأولى).
  final List<Map<String, dynamic>> older;
  final bool hasMore;
  final bool loadingMore;
  final bool moreError;

  AuditState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    List<Map<String, dynamic>>? older,
    bool? hasMore,
    bool? loadingMore,
    bool? moreError,
  }) =>
      AuditState(
        future: future ?? this.future,
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        older: older ?? this.older,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        moreError: moreError ?? this.moreError,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, older, hasMore, loadingMore, moreError];
}

/// منطق سجل العمليات: تحميل، فلتر المتجر، وسحب للتحديث.
class AuditCubit extends Cubit<AuditState> {
  AuditCubit({AuditRepo? repo})
      : _repo = repo ?? const ApiAuditRepo(),
        super(AuditState(future: Future<List<Map<String, dynamic>>>.value(const []))) {
    _repo.restaurants().then((r) {
      if (!isClosed) emit(state.copyWith(restaurants: r));
    }).catchError((_) {});
    load();
  }

  final AuditRepo _repo;

  /// التحميل. الفلترة بتتم هنا مش على السيرفر: صفوف إعدادات المنصة
  /// (`restaurant_id = null`) لازم تفضل ظاهرة مع أي متجر مختار، والـAPI بيفلتر
  /// بـ restaurant_id بس فبيرميها. عشان كده بنجيب السجل كله ونفلتر في الكلاينت.
  String? _cursor;

  List<Map<String, dynamic>> _filter(List<Map<String, dynamic>> rows) {
    final rid = state.rid;
    return rid == null
        ? rows
        : rows.where((r) => r['restaurant_id'] == null || r['restaurant_id'] == rid).toList();
  }

  void load() {
    _cursor = null;
    final f = _repo.logsPage().then((p) {
      _cursor = p.nextCursor;
      if (!isClosed) emit(state.copyWith(hasMore: p.hasMore && p.nextCursor != null));
      return _filter(p.rows);
    });
    emit(state.copyWith(future: f, older: const [], hasMore: false, loadingMore: false, moreError: false));
  }

  /// «حمّل الأقدم»: صفحة تانية بـbefore، بتتضاف تحت اللي ظاهر.
  Future<void> loadOlder() async {
    final c = _cursor;
    if (c == null || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true, moreError: false));
    try {
      final p = await _repo.logsPage(before: c);
      if (isClosed) return;
      _cursor = p.nextCursor;
      emit(state.copyWith(
        older: [...state.older, ..._filter(p.rows)],
        hasMore: p.hasMore && p.nextCursor != null,
        loadingMore: false,
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loadingMore: false, moreError: true));
    }
  }

  /// Pull-to-refresh: بنفضّى الكاش عشان السحب يجيب داتا جديدة فعلًا.
  Future<void> reload() async {
    _repo.clearCache();
    load();
    try {
      await state.future;
    } catch (_) {}
  }

  void setRestaurant(String? v) {
    emit(state.copyWith(rid: v, clearRid: v == null));
    load();
  }
}
