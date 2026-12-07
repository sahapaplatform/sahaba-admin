import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/order_status_repo.dart';

/// حالة حوار الطلب: علم الانشغال بس.
class OrderDialogState extends Equatable {
  const OrderDialogState({this.busy = false});

  final bool busy;

  @override
  List<Object?> get props => [busy];
}

/// نتيجة تغيير الحالة، والحوار بيتصرف حسبها.
sealed class OrderStatusOutcome {
  const OrderStatusOutcome();
}

/// الإلغاء محتاج سبب: الحوار بيتقفل والصفحة بتسأل.
class OrderCancelRequested extends OrderStatusOutcome {
  const OrderCancelRequested();
}

class OrderStatusChanged extends OrderStatusOutcome {
  const OrderStatusChanged();
}

class OrderStatusFailed extends OrderStatusOutcome {
  const OrderStatusFailed(this.message);
  final String message;
}

/// منطق الحوار: تغيير حالة الطلب.
class OrderDialogCubit extends Cubit<OrderDialogState> {
  final OrderStatusRepo _repo;
  final String orderId;

  OrderDialogCubit(this.orderId, {OrderStatusRepo? repo})
    : _repo = repo ?? const ApiOrderStatusRepo(),
      super(const OrderDialogState());

  Future<OrderStatusOutcome> setStatus(String s) async {
    if (s == 'cancelled') return const OrderCancelRequested();
    emit(const OrderDialogState(busy: true));
    try {
      await _repo.setStatus(orderId, s);
      return const OrderStatusChanged();
    } catch (e) {
      if (!isClosed) emit(const OrderDialogState(busy: false));
      return OrderStatusFailed(errText(e));
    }
  }
}
