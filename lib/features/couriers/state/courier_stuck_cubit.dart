import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/courier_stuck_repo.dart';

/// حالة شاشة «طلبات محتاجة تدخل»: الطلبات (Future للـLoader) وعلم الانشغال.
class CourierStuckState extends Equatable {
  const CourierStuckState({this.orders, this.busy = false});

  final Future<dynamic>? orders;
  final bool busy;

  CourierStuckState copyWith({Future<dynamic>? orders, bool? busy}) =>
      CourierStuckState(orders: orders ?? this.orders, busy: busy ?? this.busy);

  @override
  List<Object?> get props => [orders, busy];
}

/// منطق الشاشة: التحميل، المناديب المتاحين لإعادة الإسناد، والإجراءات الأربعة.
/// كل إجراء بيرجّع (رسالة، isError) والشاشة بتعرض الـtoast؛ null لو فيه إجراء شغال.
class CourierStuckCubit extends Cubit<CourierStuckState> {
  final CourierStuckRepo _repo;

  CourierStuckCubit({CourierStuckRepo? repo})
    : _repo = repo ?? const ApiCourierStuckRepo(),
      super(const CourierStuckState()) {
    load();
  }

  void load() => emit(state.copyWith(orders: _repo.stuck()));

  Future<(String, bool)?> _run(Future<void> Function() fn, String done) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    try {
      await fn();
      if (!isClosed) load();
      return (done, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// المناديب اللى ينفع يتسندلهم الطلب: نشيط، متاح، مفيش طلب حالى، ومش نفس المندوب.
  Future<List<Map<String, dynamic>>> availableCouriers(
    Map<String, dynamic> o,
  ) async {
    final j = await _repo.couriers() as Map;
    return (j['couriers'] as List)
        .cast<Map<String, dynamic>>()
        .where(
          (k) =>
              k['is_active'] == true &&
              k['is_available'] == true &&
              k['current_order_id'] == null &&
              k['id'] != o['courier_id'],
        )
        .toList();
  }

  Future<(String, bool)?> reassign(Map<String, dynamic> o, String courierId) =>
      _run(
        () => _repo.reassign('${o['order_id']}', courierId),
        kAssignedToNewCourier,
      );

  Future<(String, bool)?> closeOrder(Map<String, dynamic> o) =>
      _run(() => _repo.close('${o['order_id']}'), kDeactivated);

  Future<(String, bool)?> failDecision(Map<String, dynamic> o, bool approve) =>
      _run(
        () => _repo.failDecision('${o['order_id']}', approve),
        approve ? kFailureApproved : kFailureRejected,
      );

  Future<(String, bool)?> resetAttempts(Map<String, dynamic> o) {
    final d = '${o['detail']}';
    final purpose = d == 'delivery'
        ? 'delivery'
        : d == 'return'
        ? 'return'
        : 'pickup';
    return _run(
      () => _repo.resetAttempts('${o['order_id']}', purpose),
      kAttemptsReset,
    );
  }
}
