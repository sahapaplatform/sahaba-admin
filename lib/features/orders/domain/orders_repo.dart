import '../../../core/network/api.dart';

/// صفحة من الطلبات: الصفوف + هل فيه أقدم + مؤشر الصفحة اللي بعدها (`before`).
class OrdersPageData {
  const OrdersPageData(this.rows, {this.hasMore = false, this.nextCursor, this.total});
  final List<Map<String, dynamic>> rows;
  final bool hasMore;
  final String? nextCursor;

  /// العدد الكلي للفلتر (مش للي فاضل بعد الـcursor).
  final int? total;
}

/// الواجهة اللى شاشة الطلبات بتتكلم بيها مع الـAPI.
abstract class OrdersRepo {
  Future<List<Map<String, dynamic>>> restaurants();

  /// [limit] عدد الطلبات، و[restaurantId]/[status] فلتر اختيارى.
  Future<List<Map<String, dynamic>>> orders({
    required int limit,
    String? restaurantId,
    String? status,
  });

  /// صفحة واحدة + مؤشرها. `before` = `next_cursor` اللي رجع من الصفحة اللي قبله،
  /// والـAPI بيقصّ عليه بـ`date_trunc('milliseconds', created_at) desc, id desc`،
  /// فالصفوف اللي بتشارك نفس المللي ثانية ما تتكررش ولا تضيع.
  Future<OrdersPageData> ordersPage({
    required int limit,
    String? before,
    String? restaurantId,
    String? status,
  });

  void clearCache();

  Future<void> setOrderStatus(String id, String status, {String? reason});
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiOrdersRepo implements OrdersRepo {
  const ApiOrdersRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<List<Map<String, dynamic>>> orders({
    required int limit,
    String? restaurantId,
    String? status,
  }) =>
      Api.i.list('orders', query: {
        'limit': '$limit',
        'restaurant_id': ?restaurantId,
        'status': ?status,
      });

  /// الرد: {orders, total, limit, next_cursor}. `next_cursor` فاضى = مفيش أقدم.
  @override
  Future<OrdersPageData> ordersPage({
    required int limit,
    String? before,
    String? restaurantId,
    String? status,
  }) async {
    final j = await Api.i.get('orders', query: {
      'limit': '$limit',
      'before': ?before,
      'restaurant_id': ?restaurantId,
      'status': ?status,
    });
    final m = j as Map;
    final next = m['next_cursor'] as String?;
    final t = m['total'];
    return OrdersPageData(
      (m['orders'] as List).cast<Map<String, dynamic>>(),
      hasMore: next != null,
      nextCursor: next,
      total: t is int ? t : int.tryParse('$t'),
    );
  }

  @override
  void clearCache() => Api.i.clearCache();

  @override
  Future<void> setOrderStatus(String id, String status, {String? reason}) =>
      Api.i.setOrderStatus(id, status, reason: reason);
}
