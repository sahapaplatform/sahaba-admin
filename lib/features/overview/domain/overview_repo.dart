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
///
/// «نظرة عامة» هى أول شاشة بعد الدخول، فمهلتها قصيرة ومحاولة واحدة: الأربع
/// طلبات بتمشى مع بعض بـ Future.wait، فأسوأ حالة كانت 45×2 = 90 ثانية الشاشة
/// واقفة على اللوجو من غير سبب مكتوب. بقى 15 ثانية للمحاولة، ومن غير إعادة،
/// فأى تعليق بيظهر كخطأ فيه «جرّب تاني» بدل انتظار صامت.
const _overviewTimeout = NetworkLimits.critical;
const _overviewAttempts = NetworkLimits.criticalAttempts;

class ApiOverviewRepo implements OverviewRepo {
  const ApiOverviewRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() =>
      Api.i.list('restaurants', timeout: _overviewTimeout, attempts: _overviewAttempts);

  @override
  Future<List<Map<String, dynamic>>> latestOrders() => Api.i.list('orders',
      query: {'limit': '8', 'compact': '1'}, timeout: _overviewTimeout, attempts: _overviewAttempts);

  @override
  Future<List<Map<String, dynamic>>> subscriptions() =>
      Api.i.list('subscriptions', timeout: _overviewTimeout, attempts: _overviewAttempts);

  @override
  Future<Map<String, dynamic>> counts() async =>
      ((await Api.i.get('orders/counts', timeout: _overviewTimeout, attempts: _overviewAttempts)) as Map)
          .cast<String, dynamic>();

  @override
  void clearCache() => Api.i.clearCache();
}
