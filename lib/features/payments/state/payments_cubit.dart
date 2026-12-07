import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/payments_repo.dart';

class PaymentsState extends Equatable {
  const PaymentsState({
    required this.future,
    this.restaurants = const [],
    this.rid,
    this.statusFilter = 'all',
  });

  final Future<List<Map<String, dynamic>>> future;
  final List<Map<String, dynamic>> restaurants;

  /// المتجر المختار فى الفلتر (null = كل المتاجر).
  final String? rid;

  /// all | paid | failed | pending | refunded
  final String statusFilter;

  PaymentsState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? statusFilter,
  }) =>
      PaymentsState(
        future: future ?? this.future,
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        statusFilter: statusFilter ?? this.statusFilter,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, statusFilter];
}

/// منطق سجل المدفوعات: تحميل، فلتر المتجر، وفلتر الحالة.
/// الويدجت بيرسم PaymentsState بس.
class PaymentsCubit extends Cubit<PaymentsState> {
  PaymentsCubit({PaymentsRepo? repo})
      : _repo = repo ?? const ApiPaymentsRepo(),
        super(PaymentsState(future: Future<List<Map<String, dynamic>>>.value(const []))) {
    _repo.restaurants().then((r) {
      if (!isClosed) emit(state.copyWith(restaurants: r));
    }).catchError((_) {});
    load();
  }

  final PaymentsRepo _repo;

  void load() => emit(state.copyWith(future: _repo.payments(restaurantId: state.rid)));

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

  void setFilter(String f) => emit(state.copyWith(statusFilter: f));
}
