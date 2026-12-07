import '../../../core/network/api.dart';

/// الواجهة اللى صندوق المندوب بيتكلم بيها مع البيانات.
/// الويدجت والكوبيت مبيعرفوش حاجة عن الشبكة، وده اللى بيخلّى الاختبار يمرّر fake.
abstract class CourierBoxRepo {
  Future<dynamic> info(String orderId);
  Future<List<Map<String, dynamic>>> couriers();
  Future<void> assign(String orderId, String courierId);
  Future<void> unassign(String orderId);
  Future<Map<String, dynamic>> reissueCodes(String orderId);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCourierBoxRepo implements CourierBoxRepo {
  const ApiCourierBoxRepo();

  @override
  Future<dynamic> info(String orderId) => Api.i.get('orders/$orderId/courier-info');

  @override
  Future<List<Map<String, dynamic>>> couriers() async {
    final j = await Api.i.get('couriers') as Map;
    return (j['couriers'] as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<void> assign(String orderId, String courierId) async {
    await Api.i.post('orders/$orderId/assign', {'courier_id': courierId});
  }

  @override
  Future<void> unassign(String orderId) async {
    await Api.i.post('orders/$orderId/unassign', {});
  }

  @override
  Future<Map<String, dynamic>> reissueCodes(String orderId) async =>
      (await Api.i.post('orders/$orderId/reissue-codes', {}) as Map).cast<String, dynamic>();

  @override
  void clearCache() => Api.i.clearCache();
}
