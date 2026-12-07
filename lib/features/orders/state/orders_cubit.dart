import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/orders_repo.dart';

/// حالة شاشة الطلبات: المتاجر، الفلاتر، آخر طلب، وعدد الطلبات المعروضة.
class OrdersState extends Equatable {
  const OrdersState({
    this.future,
    this.restaurants = const [],
    this.rid,
    this.status,
    this.limit = 50,
  });

  final Future<List<Map<String, dynamic>>>? future;

  /// المتاجر لفلتر المتجر وللبحث باسمه فى الصفوف.
  final List<Map<String, dynamic>> restaurants;

  /// فلتر المتجر (null = كل المتاجر).
  final String? rid;

  /// فلتر الحالة (null = كل الحالات).
  final String? status;

  /// عدد الطلبات المطلوبة؛ «عرض المزيد» بيزوّدها ٥٠.
  final int limit;

  OrdersState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? status,
    bool clearStatus = false,
    int? limit,
  }) =>
      OrdersState(
        future: future ?? this.future,
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        status: clearStatus ? null : (status ?? this.status),
        limit: limit ?? this.limit,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, status, limit];
}

/// منطق الطلبات: التحميل، الفلاتر، التحديث كل ٣٠ ثانية فى السكوت،
/// وإلغاء الطلب بسبب. الشاشة بترسم OrdersState بس.
class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepo _repo;
  Timer? _timer;

  OrdersCubit({OrdersRepo? repo, bool autoRefresh = true})
    : _repo = repo ?? const ApiOrdersRepo(),
      super(const OrdersState()) {
    _loadRestaurants();
    load();
    // تحديث صامت كل ٣٠ ثانية: الطلبات بتتغيّر من المطعم، والشاشة لازم تلحقها
    // من غير ما اللودر يرجّع يلف.
    if (autoRefresh) {
      _timer = Timer.periodic(const Duration(seconds: 30), (_) => silentLoad());
    }
  }

  Future<void> _loadRestaurants() async {
    try {
      final r = await _repo.restaurants();
      if (!isClosed) emit(state.copyWith(restaurants: r));
    } catch (_) {
      // الفلتر بيشتغل من غير أسماء المتاجر؛ مفيش داعى نزعّق.
    }
  }

  Future<List<Map<String, dynamic>>> _fetch() => _repo.orders(
        limit: state.limit,
        restaurantId: state.rid,
        status: state.status,
      );

  void load() => emit(state.copyWith(future: _fetch()));

  /// تحديث فى السكوت: لو نجح بنستبدل النتيجة من غير لودر، ولو فشل بنسيب
  /// اللى معروض زى ما هو.
  void silentLoad() {
    _fetch().then((v) {
      if (!isClosed) emit(state.copyWith(future: Future.value(v)));
    }).catchError((_) {});
  }

  void setRestaurant(String? rid) {
    emit(rid == null ? state.copyWith(clearRid: true) : state.copyWith(rid: rid));
    load();
  }

  void setStatus(String? status) {
    emit(status == null ? state.copyWith(clearStatus: true) : state.copyWith(status: status));
    load();
  }

  /// «عرض المزيد»: ٥٠ كمان.
  void loadMore() {
    emit(state.copyWith(limit: state.limit + 50));
    load();
  }

  /// Pull-to-refresh: بيمسح الكاش عشان الشاشة تجيب الداتا من جديد، ويستنى النتيجة.
  Future<void> reload() async {
    _repo.clearCache();
    load();
    try {
      await state.future;
    } catch (_) {}
  }

  /// إلغاء طلب بسبب اختيارى. بيرجع (رسالة، فيه خطأ؟) والشاشة بتطلّع التوست.
  Future<(String, bool)> cancelOrder(String id, String reason) async {
    try {
      await _repo.setOrderStatus(id, 'cancelled', reason: reason);
      load();
      return (kOrderCancelled, false);
    } catch (e) {
      load();
      return (errText(e), true);
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
