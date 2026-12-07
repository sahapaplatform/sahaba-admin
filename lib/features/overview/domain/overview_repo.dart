import '../../../core/core.dart';

/// الواجهة اللى شاشة «نظرة عامة» بتتكلم بيها مع الـAPI.
abstract class OverviewRepo {
  Future<List<Map<String, dynamic>>> restaurants();

  /// آخر ٨ طلبات بس (compact) — الأرقام بتيجى من عدّاد السيرفر.
  Future<List<Map<String, dynamic>>> latestOrders();
  Future<List<Map<String, dynamic>>> subscriptions();
  Future<Map<String, dynamic>> counts();
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiOverviewRepo implements OverviewRepo {
  const ApiOverviewRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<List<Map<String, dynamic>>> latestOrders() =>
      Api.i.list('orders', query: {'limit': '8', 'compact': '1'});

  @override
  Future<List<Map<String, dynamic>>> subscriptions() =>
      Api.i.list('subscriptions');

  @override
  Future<Map<String, dynamic>> counts() async =>
      ((await Api.i.get('orders/counts')) as Map).cast<String, dynamic>();

  @override
  void clearCache() => Api.i.clearCache();
}
