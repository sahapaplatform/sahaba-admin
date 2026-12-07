import '../../../core/core.dart';

/// الواجهة اللى شاشة «أداء المناديب» بتتكلم بيها مع الـAPI.
abstract class CourierPerformanceRepo {
  /// GET courier-performance?from=&to= (أيام بتوقيت القاهرة، الاتنين داخلين).
  Future<dynamic> performance({required String from, required String to});
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCourierPerformanceRepo implements CourierPerformanceRepo {
  const ApiCourierPerformanceRepo();

  @override
  Future<dynamic> performance({required String from, required String to}) =>
      Api.i.get('courier-performance', query: {'from': from, 'to': to});
}
