import '../../../core/core.dart';

/// الواجهة اللى لوحة «مكان المندوب» بتتكلم بيها مع الـAPI.
abstract class CourierLocationRepo {
  /// GET orders/:id/courier-location
  Future<dynamic> location(String orderId);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCourierLocationRepo implements CourierLocationRepo {
  const ApiCourierLocationRepo();

  @override
  Future<dynamic> location(String orderId) =>
      Api.i.get('orders/$orderId/courier-location');
}
