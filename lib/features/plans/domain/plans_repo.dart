import '../../../core/core.dart';

/// الواجهة اللى شاشة الباقات بتتكلم بيها مع الـAPI.
abstract class PlansRepo {
  Future<List<Map<String, dynamic>>> plans();
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiPlansRepo implements PlansRepo {
  const ApiPlansRepo();

  @override
  Future<List<Map<String, dynamic>>> plans() => Api.i.list('plans');

  @override
  void clearCache() => Api.i.clearCache();
}
