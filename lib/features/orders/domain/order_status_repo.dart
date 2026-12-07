import '../../../core/network/api.dart';

/// الواجهة اللى حوار الطلب بيغيّر بيها الحالة.
abstract class OrderStatusRepo {
  Future<void> setStatus(String orderId, String status);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiOrderStatusRepo implements OrderStatusRepo {
  const ApiOrderStatusRepo();

  @override
  Future<void> setStatus(String orderId, String status) =>
      Api.i.setOrderStatus(orderId, status);
}
