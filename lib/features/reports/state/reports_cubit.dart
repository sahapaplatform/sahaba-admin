import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/core.dart';

const Object _unset = Object();

/// حالة صفحة التقارير: التقرير المفتوح، البحث، الشهر، المتجر المختار، وطلب البيانات.
class ReportsState extends Equatable {
  final String? open;
  final String q;
  final DateTime month;
  final List<Map<String, dynamic>> restaurants;
  final String? rid;
  final int days;
  final Future<Map<String, dynamic>>? future;

  const ReportsState({
    this.open,
    this.q = '',
    required this.month,
    this.restaurants = const [],
    this.rid,
    this.days = 7,
    this.future,
  });

  bool get isApiReport => open != null && open != 'billing' && open != 'payments';
  bool get hasMonth => open == 'items' || open == 'cancellations' || open == 'peak' || open == 'coupons';
  bool get hasStore => open == 'items' || open == 'cancellations' || open == 'peak';

  bool get isCurrentMonth {
    final n = DateTime.now();
    return month.year == n.year && month.month == n.month;
  }

  ReportsState copyWith({
    Object? open = _unset,
    String? q,
    DateTime? month,
    List<Map<String, dynamic>>? restaurants,
    Object? rid = _unset,
    int? days,
    Future<Map<String, dynamic>>? future,
  }) =>
      ReportsState(
        open: identical(open, _unset) ? this.open : open as String?,
        q: q ?? this.q,
        month: month ?? this.month,
        restaurants: restaurants ?? this.restaurants,
        rid: identical(rid, _unset) ? this.rid : rid as String?,
        days: days ?? this.days,
        future: future,
      );

  @override
  List<Object?> get props => [open, q, month, restaurants, rid, days, future];
}

/// منطق صفحة التقارير: فتح تقرير، تغيير الشهر/المتجر، وجلب البيانات من الـAPI.
class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit() : super(ReportsState(month: _firstOfMonth()));

  static DateTime _firstOfMonth() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, 1);
  }

  /// الافتراضي «كل المتاجر» — المتجر مطلوب بس لمبيعات الأصناف وبيتحدد عند فتحها.
  Future<void> loadRestaurants() async {
    try {
      final r = await Api.i.list('restaurants');
      emit(state.copyWith(restaurants: r));
    } catch (_) {}
  }

  void setQuery(String v) => emit(state.copyWith(q: v));

  void openReport(String key) {
    var next = state.copyWith(open: key);
    if (key == 'items' && next.rid == null && next.restaurants.isNotEmpty) {
      next = next.copyWith(rid: '${next.restaurants.first['id']}');
    }
    emit(next);
    if (next.isApiReport) load();
  }

  void closeReport() => emit(state.copyWith(open: null));

  void shiftMonth(int d) {
    emit(state.copyWith(month: DateTime(state.month.year, state.month.month + d, 1)));
    load();
  }

  void setDays(int d) {
    emit(state.copyWith(days: d));
    load();
  }

  void setRid(String? v) {
    emit(state.copyWith(rid: v));
    load();
  }

  /// إعادة الجلب بنفس الاختيارات الحالية.
  void load() => emit(state.copyWith(future: _fetch()));

  /// زرار التحديث: يفضّى الكاش الأول.
  void refresh() {
    Api.i.clearCache();
    if (state.isApiReport) load();
  }

  /// السحب للتحديث.
  Future<void> reload() async {
    Api.i.clearCache();
    if (state.isApiReport) load();
    try {
      await state.future;
    } catch (_) {}
  }

  Future<Map<String, dynamic>> _fetch() async {
    Api.i.clearCache();
    final m = '${state.month.year}-${'${state.month.month}'.padLeft(2, '0')}-01';
    return await Api.i.get('reports', query: {
      'type': state.open!,
      if (state.hasMonth) 'month': m,
      if (state.rid != null && state.hasStore) 'restaurant_id': state.rid!,
      if (state.open == 'idle') 'days': '${state.days}',
    }) as Map<String, dynamic>;
  }
}
