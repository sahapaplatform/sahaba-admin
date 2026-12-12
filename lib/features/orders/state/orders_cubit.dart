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
    this.older = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.moreError = false,
  });

  final Future<List<Map<String, dynamic>>>? future;

  /// المتاجر لفلتر المتجر وللبحث باسمه فى الصفوف.
  final List<Map<String, dynamic>> restaurants;

  /// فلتر المتجر (null = كل المتاجر).
  final String? rid;

  /// فلتر الحالة (null = كل الحالات).
  final String? status;

  /// حجم الصفحة الواحدة (الـAPI سقفه ٥٠٠).
  final int limit;

  /// الصفحات الأقدم اللى اتجابت بـ«حمّل الأقدم»، بتترسم تحت الصفحة الأولى.
  final List<Map<String, dynamic>> older;

  /// فيه أقدم من اللي معروض؟ (من `next_cursor`).
  final bool hasMore;

  /// صفحة أقدم بتتحمّل دلوقتى.
  final bool loadingMore;

  /// آخر محاولة لتحميل الأقدم فشلت.
  final bool moreError;

  OrdersState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? status,
    bool clearStatus = false,
    int? limit,
    List<Map<String, dynamic>>? older,
    bool? hasMore,
    bool? loadingMore,
    bool? moreError,
  }) =>
      OrdersState(
        future: future ?? this.future,
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        status: clearStatus ? null : (status ?? this.status),
        limit: limit ?? this.limit,
        older: older ?? this.older,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        moreError: moreError ?? this.moreError,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, status, limit, older, hasMore, loadingMore, moreError];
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

  /// مؤشر الصفحة اللي بعدها من `next_cursor` (`<created_at>|<id>`).
  String? _cursor;

  /// الصفحة الأولى: بتحدّد المؤشر و`hasMore` وبترجّع الصفوف للـLoader.
  Future<List<Map<String, dynamic>>> _fetchFirstPage() async {
    final p = await _repo.ordersPage(
      limit: state.limit,
      restaurantId: state.rid,
      status: state.status,
    );
    _cursor = p.nextCursor;
    if (!isClosed) emit(state.copyWith(hasMore: p.nextCursor != null));
    return p.rows;
  }

  void load() {
    _cursor = null;
    emit(state.copyWith(
      future: _fetchFirstPage(),
      older: const [],
      hasMore: false,
      loadingMore: false,
      moreError: false,
    ));
  }

  /// «حمّل الأقدم»: صفحة تانية بـ`before`، بتتضاف تحت اللي ظاهر.
  Future<void> loadOlder() async {
    final c = _cursor;
    if (c == null || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true, moreError: false));
    try {
      final p = await _repo.ordersPage(
        limit: state.limit,
        before: c,
        restaurantId: state.rid,
        status: state.status,
      );
      if (isClosed) return;
      _cursor = p.nextCursor;
      emit(state.copyWith(
        older: [...state.older, ...p.rows],
        hasMore: p.nextCursor != null,
        loadingMore: false,
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loadingMore: false, moreError: true));
    }
  }

  /// تحديث فى السكوت: لو نجح بنستبدل الصفحة الأولى من غير لودر، ولو فشل بنسيب
  /// اللى معروض زى ما هو.
  void silentLoad() {
    _repo
        .ordersPage(limit: state.limit, restaurantId: state.rid, status: state.status)
        .then((p) {
      if (isClosed) return;
      _cursor = p.nextCursor;
      emit(state.copyWith(future: Future.value(p.rows), hasMore: p.nextCursor != null));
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
