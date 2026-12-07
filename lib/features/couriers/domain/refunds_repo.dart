import '../../../core/network/api.dart';

/// الواجهة اللى شاشة الاستردادات بتتكلم بيها مع البيانات.
abstract class RefundsRepo {
  Future<List<Map<String, dynamic>>> list();
  Future<void> retry(String id);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiRefundsRepo implements RefundsRepo {
  const ApiRefundsRepo();

  @override
  Future<List<Map<String, dynamic>>> list() async {
    final j = await Api.i.get('refunds') as Map;
    return (j['refunds'] as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<void> retry(String id) async {
    await Api.i.post('refunds/$id/retry', {});
  }

  @override
  void clearCache() => Api.i.clearCache();
}
