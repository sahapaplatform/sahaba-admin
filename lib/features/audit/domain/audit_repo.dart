import '../../../core/network/api.dart';

/// صفحة من السجل: الصفوف + هل فيه أقدم + مؤشر الصفحة اللي بعدها (`before`).
class AuditPageData {
  const AuditPageData(this.rows, {this.hasMore = false, this.nextCursor});
  final List<Map<String, dynamic>> rows;
  final bool hasMore;
  final String? nextCursor;
}

/// الواجهة اللى شاشة السجل بتتكلم بيها مع البيانات.
abstract class AuditRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<List<Map<String, dynamic>>> logs({String? restaurantId});
  Future<AuditPageData> logsPage({String? before});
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
        query: {'restaurant_id': ?restaurantId},
      );

  /// الرد: {logs, has_more, next_cursor}؛ `before` = created_at ثم | ثم id (v305).
  @override
  Future<AuditPageData> logsPage({String? before}) async {
    final j = await Api.i.get('audit-logs', query: {'before': ?before});
    final m = j as Map;
    return AuditPageData(
      (m['logs'] as List).cast<Map<String, dynamic>>(),
      hasMore: m['has_more'] == true,
      nextCursor: m['next_cursor'] as String?,
    );
  }

  @override
  void clearCache() => Api.i.clearCache();
}
