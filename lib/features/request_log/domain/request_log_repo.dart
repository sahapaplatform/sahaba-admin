import '../../../core/network/api.dart';

/// صفحة من سجل طلبات الأدمن (قراءة بس): الصفوف + هل فيه أقدم + مؤشر `before`.
class RequestLogPage {
  const RequestLogPage(this.rows, {this.hasMore = false, this.nextCursor});
  final List<Map<String, dynamic>> rows;
  final bool hasMore;
  final String? nextCursor;
}

/// فلاتر السيرفر: from/to ISO، actor_id (uuid)، status (٣ أرقام).
abstract class RequestLogRepo {
  Future<RequestLogPage> page({String? from, String? to, String? actorId, String? status, String? before});
}

/// GET admin/request-logs → {logs, has_more, next_cursor}. مفيش أي كتابة.
class ApiRequestLogRepo implements RequestLogRepo {
  const ApiRequestLogRepo();

  @override
  Future<RequestLogPage> page({String? from, String? to, String? actorId, String? status, String? before}) async {
    final j = await Api.i.get('request-logs', query: {
      'limit': '100',
      'from': ?from,
      'to': ?to,
      'actor_id': ?actorId,
      'status': ?status,
      'before': ?before,
    });
    final m = j as Map;
    return RequestLogPage(
      (m['logs'] as List).cast<Map<String, dynamic>>(),
      hasMore: m['has_more'] == true,
      nextCursor: m['next_cursor'] as String?,
    );
  }
}
