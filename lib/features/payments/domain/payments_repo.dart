import '../../../core/network/api.dart';

/// الواجهة اللى سجل المدفوعات بيتكلم بيها مع البيانات.
abstract class PaymentsRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<List<Map<String, dynamic>>> payments({String? restaurantId});
  void clearCache();
}

/// التنفيذ الحقيقي فوق Api.i.
class ApiPaymentsRepo implements PaymentsRepo {
  const ApiPaymentsRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<List<Map<String, dynamic>>> payments({String? restaurantId}) => Api.i.list(
        'payments',
        query: {if (restaurantId != null) 'restaurant_id': restaurantId},
      );

  @override
  void clearCache() => Api.i.clearCache();
}
