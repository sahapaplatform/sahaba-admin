import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/payments_repo.dart';

/// نوع رد قايمة المدفوعات: الصفوف + عدّاد «تحتاج مراجعة» اللى السيرفر بيحسبه.
typedef PaymentsPayload = ({int reviewCount, List<Map<String, dynamic>> rows});

class PaymentsState extends Equatable {
  const PaymentsState({
    required this.future,
    this.restaurants = const [],
    this.rid,
    this.statusFilter = 'all',
    this.busy = false,
  });

  final Future<PaymentsPayload> future;
  final List<Map<String, dynamic>> restaurants;

  /// المتجر المختار فى الفلتر (null = كل المتاجر).
  final String? rid;

  /// all | paid | failed | pending | refunded | under_review
  final String statusFilter;

  /// استرداد شغال دلوقتى (بيمنع الضغط مرتين على نفس الزرار).
  final bool busy;

  PaymentsState copyWith({
    Future<PaymentsPayload>? future,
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

/// منطق سجل المدفوعات: تحميل، فلتر المتجر، فلتر الحالة، واسترداد دفعة تحت المراجعة.
/// الويدجت بيرسم PaymentsState بس.
class PaymentsCubit extends Cubit<PaymentsState> {
  PaymentsCubit({PaymentsRepo? repo})
      : _repo = repo ?? const ApiPaymentsRepo(),
        super(PaymentsState(
            future: Future<PaymentsPayload>.value((reviewCount: 0, rows: const <Map<String, dynamic>>[])))) {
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
  /// الـ409 من السيرفر بيقول إن الاسترداد اتعمل قبل كده أو الحالة اتغيرت،
  /// والنص هنا بتاعنا لأن جسم الرد مافيهوش عربى: {error: REFUND_ALREADY_REQUESTED}
  /// أو {error: INVALID_STATUS_TRANSITION}.
  /// [fundedBy] إجبارى: `store` (المتجر يتحمّل) أو `sahaba` (سحابة تتحمّل).
  Future<(String, bool)> refund(Map<String, dynamic> p, {required String fundedBy}) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      final res = await _repo.refund('${p['id']}', fundedBy: fundedBy);
      _repo.clearCache();
      load();
      // order_untouched: السيرفر بيأكد إن الأوردر ماتغيّرش — بنقوله للمشرف بالنص.
      final untouched = res['order_untouched'] == true;
      return (untouched ? '$kPayRefundSent — $kRefundOrderUntouched' : kPayRefundSent, false);
    } on ApiException catch (e) {
      if (e.status == 409) {
        return (e.code == 'INVALID_STATUS_TRANSITION' ? kPayRefundNotReview : kPayRefundAlready, true);
      }
      return (errText(e), true);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
