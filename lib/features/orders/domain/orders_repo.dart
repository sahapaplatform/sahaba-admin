import '../../../core/network/api.dart';

/// الواجهة اللى شاشة الطلبات بتتكلم بيها مع الـAPI.
abstract class OrdersRepo {
  Future<List<Map<String, dynamic>>> restaurants();

  /// [limit] عدد الطلبات، و[restaurantId]/[status] فلتر اختيارى.
  Future<List<Map<String, dynamic>>> orders({
    required int limit,
    String? restaurantId,
    String? status,
  });

  void clearCache();

  Future<void> setOrderStatus(String id, String status, {String? reason});
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiOrdersRepo implements OrdersRepo {
  const ApiOrdersRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<List<Map<String, dynamic>>> orders({
    required int limit,
    String? restaurantId,
    String? status,
  }) =>
      Api.i.list('orders', query: {
        'limit': '$limit',
        if (restaurantId != null) 'restaurant_id': restaurantId,
        if (status != null) 'status': status,
      });

  @override
  void clearCache() => Api.i.clearCache();

  @override
  Future<void> setOrderStatus(String id, String status, {String? reason}) =>
      Api.i.setOrderStatus(id, status, reason: reason);
}
