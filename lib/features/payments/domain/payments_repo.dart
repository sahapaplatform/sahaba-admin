import '../../../core/network/api.dart';

/// الواجهة اللى سجل المدفوعات بيتكلم بيها مع البيانات.
abstract class PaymentsRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<List<Map<String, dynamic>>> payments({String? restaurantId});

  /// استرداد دفعة تحت المراجعة: POST admin/payments/:id/refund.
  Future<void> refund(String id);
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
        query: {'restaurant_id': ?restaurantId},
      );

  @override
  Future<void> refund(String id) async {
    await Api.i.post('payments/$id/refund', const {});
  }

  @override
  void clearCache() => Api.i.clearCache();
}
