import '../../../core/network/api.dart';

/// الواجهة اللى شاشة المناديب بتتكلم بيها مع البيانات.
abstract class CouriersRepo {
  Future<dynamic> list();
  Future<Map<String, dynamic>> create(Map<String, dynamic> body);
  Future<void> update(String id, Map<String, dynamic> body);
  Future<String> newCode(String id);
  Future<Map<String, dynamic>> revokeSessions(String id);
  Future<void> setSystemEnabled(bool enabled);

  /// حفظ مستند مندوب (upsert على النوع): {type, number, expires_on, note}.
  /// اختياري بالكامل — مفيش أي بلوك على الإسناد.
  Future<void> saveDocument(String id, Map<String, dynamic> body);

  /// مسح مستند مندوب بالنوع (national_id / driving_license / vehicle_license).
  Future<void> removeDocument(String id, String type);
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCouriersRepo implements CouriersRepo {
  const ApiCouriersRepo();

  @override
  Future<dynamic> list() => Api.i.get('couriers');

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async =>
      (await Api.i.post('couriers', body) as Map).cast<String, dynamic>();

  @override
  Future<void> update(String id, Map<String, dynamic> body) =>
      Api.i.patch('couriers/$id', body);

  @override
  Future<String> newCode(String id) async {
    final j = await Api.i.post('couriers/$id/code', {}) as Map;
    return '${j['activation_code']}';
  }

  /// POST admin/couriers/:id/revoke-sessions — بيرجّع {courier: {id, name, app_code_version}}.
  @override
  Future<Map<String, dynamic>> revokeSessions(String id) async =>
      (await Api.i.post('couriers/$id/revoke-sessions', {}) as Map)
          .cast<String, dynamic>();

  @override
  Future<void> setSystemEnabled(bool enabled) async {
    await Api.i.post('courier-toggle', {'enabled': enabled});
  }

  @override
  Future<void> saveDocument(String id, Map<String, dynamic> body) =>
      Api.i.post('couriers/$id/documents', body);

  @override
  Future<void> removeDocument(String id, String type) =>
      Api.i.delete('couriers/$id/documents/$type');

  @override
  void clearCache() => Api.i.clearCache();
}
