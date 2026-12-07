import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/payments_repo.dart';

class PaymentsState extends Equatable {
  const PaymentsState({
    required this.future,
    this.restaurants = const [],
    this.rid,
    this.statusFilter = 'all',
    this.busy = false,
  });

  final Future<List<Map<String, dynamic>>> future;
  final List<Map<String, dynamic>> restaurants;

  /// المتجر المختار فى الفلتر (null = كل المتاجر).
  final String? rid;

  /// all | paid | failed | pending | refunded | under_review
  final String statusFilter;

  /// استرداد شغال دلوقتى (بيمنع الضغط مرتين على نفس الزرار).
  final bool busy;

  PaymentsState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? statusFilter,
    bool? busy,
  }) =>
      PaymentsState(
        future: future ?? this.future,
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        statusFilter: statusFilter ?? this.statusFilter,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, statusFilter, busy];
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

  /// استرداد دفعة تحت المراجعة. بيرجّع (رسالة، فيه خطأ؟) بدل ما الويدجت تمسك استثناء.
  ///
  /// ملاحظة: لما الـAPI يرد 409 معناه إن السيرفر بيعيد المحاولة لوحده، ونصه
  /// («بيتعاد تلقائيًا — محاولة X من 8») بيتقرا من جسم الرد. لحد ما شكل الجسم
  /// يتأكد من الـAPI، بنعرض رسالة الخطأ العادية.
  Future<(String, bool)> refund(Map<String, dynamic> p) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      await _repo.refund('${p['id']}');
      _repo.clearCache();
      load();
      return (kPayRefundSent, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
