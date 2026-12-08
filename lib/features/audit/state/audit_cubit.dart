import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/audit_repo.dart';

class AuditState extends Equatable {
  const AuditState({required this.future, this.restaurants = const [], this.rid});

  final Future<List<Map<String, dynamic>>> future;
  final List<Map<String, dynamic>> restaurants;

  /// فلتر المتجر (null = الكل).
  final String? rid;

  AuditState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
  }) =>
      AuditState(
        future: future ?? this.future,
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
      );

  @override
  List<Object?> get props => [future, restaurants, rid];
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
  void load() {
    final rid = state.rid;
    emit(state.copyWith(
      future: _repo.logs().then((rows) => rid == null
          ? rows
          : rows
              .where((r) => r['restaurant_id'] == null || r['restaurant_id'] == rid)
              .toList()),
    ));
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
