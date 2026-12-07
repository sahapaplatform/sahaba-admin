import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/coupons_repo.dart';

class CouponsState extends Equatable {
  const CouponsState({
    this.future,
    this.restaurants = const [],
    this.rid,
    this.query = '',
    this.busy = false,
  });

  final Future<List<Map<String, dynamic>>>? future;

  /// المتاجر لاختيار المتجر وللبحث باسمه.
  final List<Map<String, dynamic>> restaurants;

  /// المتجر المختار في الفلتر (null = كل المتاجر).
  final String? rid;
  final String query;
  final bool busy;

  CouponsState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? query,
    bool? busy,
  }) => CouponsState(
    future: future ?? this.future,
    restaurants: restaurants ?? this.restaurants,
    rid: clearRid ? null : (rid ?? this.rid),
    query: query ?? this.query,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [future, restaurants, rid, query, busy];
}

/// منطق الكوبونات: القايمة، فلتر المتجر، البحث، والتفعيل/المسح.
class CouponsCubit extends Cubit<CouponsState> {
  final CouponsRepo _repo;

  CouponsCubit({CouponsRepo? repo})
    : _repo = repo ?? const ApiCouponsRepo(),
      super(const CouponsState()) {
    _loadRestaurants();
    load();
  }

  CouponsRepo get repo => _repo;

  Future<void> _loadRestaurants() async {
    try {
      final r = await _repo.restaurants();
      if (!isClosed) emit(state.copyWith(restaurants: r));
    } catch (_) {}
  }

  void load() =>
      emit(state.copyWith(future: _repo.list(restaurantId: state.rid)));

  void setRestaurant(String? rid) {
    emit(
      rid == null ? state.copyWith(clearRid: true) : state.copyWith(rid: rid),
    );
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

  static List<Map<String, dynamic>> filter(
    List<Map<String, dynamic>> all,
    List<Map<String, dynamic>> rs,
    String q,
  ) {
    final t = q.trim();
    if (t.isEmpty) return all;
    return all.where((c) {
      final r = rs.where((x) => x['id'] == c['restaurant_id']);
      return '${c['code']}'.toLowerCase().contains(t.toLowerCase()) ||
          (r.isNotEmpty && storeMatches(r.first, t));
    }).toList();
  }

  static String restaurantName(List<Map<String, dynamic>> rs, dynamic id) =>
      rs.firstWhere((r) => r['id'] == id, orElse: () => {'name': '-'})['name']
          as String;

  Future<(String, bool)> save({
    String? couponId,
    required String? rid,
    required Map<String, dynamic> body,
  }) async {
    emit(state.copyWith(busy: true));
    try {
      if (couponId == null) {
        await _repo.create({'restaurant_id': rid, ...body});
      } else {
        await _repo.update(couponId, body);
      }
      _repo.clearCache();
      load();
      return (kSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  Future<(String, bool)> setActive(Map<String, dynamic> c, bool v) async {
    emit(state.copyWith(busy: true));
    try {
      await _repo.setActive('${c['id']}', v);
      load();
      return (v ? kActivated : kDeactivated, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  Future<(String, bool)> remove(Map<String, dynamic> c) async {
    emit(state.copyWith(busy: true));
    try {
      await _repo.remove('${c['id']}');
      _repo.clearCache();
      load();
      return (kDeleted, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
