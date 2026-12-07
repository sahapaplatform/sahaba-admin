import '../../../core/core.dart';

/// الواجهة اللى شاشة «طلبات محتاجة تدخل» بتتكلم بيها مع الـAPI.
abstract class CourierStuckRepo {
  /// GET courier-stuck: خريطة فيها `orders`.
  Future<dynamic> stuck();

  /// GET couriers: خريطة فيها `couriers`.
  Future<dynamic> couriers();

  Future<void> reassign(String orderId, String courierId);
  Future<void> close(String orderId);
  Future<void> failDecision(String orderId, bool approve);
  Future<void> resetAttempts(String orderId, String purpose);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCourierStuckRepo implements CourierStuckRepo {
  const ApiCourierStuckRepo();

  @override
  Future<dynamic> stuck() => Api.i.get('courier-stuck');

  @override
  Future<dynamic> couriers() => Api.i.get('couriers');

  @override
  Future<void> reassign(String orderId, String courierId) async {
    await Api.i.post('orders/$orderId/reassign', {'courier_id': courierId});
  }

  @override
  Future<void> close(String orderId) async {
    await Api.i.post('orders/$orderId/close', {});
  }

  @override
  Future<void> failDecision(String orderId, bool approve) async {
    await Api.i.post('orders/$orderId/fail-decision', {'approve': approve});
  }

  @override
  Future<void> resetAttempts(String orderId, String purpose) async {
    await Api.i.post('orders/$orderId/reset-attempts', {'purpose': purpose});
  }
}
