import '../../../core/network/api.dart';

/// الواجهة اللى شاشة السجل بتتكلم بيها مع البيانات.
abstract class AuditRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<List<Map<String, dynamic>>> logs({String? restaurantId});
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiAuditRepo implements AuditRepo {
  const ApiAuditRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<List<Map<String, dynamic>>> logs({String? restaurantId}) => Api.i.list(
        'audit-logs',
        query: {if (restaurantId != null) 'restaurant_id': restaurantId},
      );

  @override
  void clearCache() => Api.i.clearCache();
}
