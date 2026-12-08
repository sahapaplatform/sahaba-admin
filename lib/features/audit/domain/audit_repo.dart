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
  Future<List<Map<String, dynamic>>> logs({String? restaurantId}) async {
    // السجل أطول من صفحة واحدة: الـAPI بيرجّع صفحة + has_more + next_cursor + total.
    // قبل كده كنا بنقرا أول صفحة بس ونقف، فكل اللى أقدم من ١٠٠ قيد كان مختفى من
    // غير ما حد يعرف. دلوقتى بنمشى الصفحات كلها من نفس المصدر لحد آخر صف.
    const pageSize = 200; // سقف الـAPI للصفحة
    final out = <Map<String, dynamic>>[];
    String? before;
    // حارس ضد حلقة لا نهائية لو الـcursor ما اتقدّمش
    for (var guard = 0; guard < 200; guard++) {
      final j = await Api.i.get('audit-logs', query: {
        'limit': '$pageSize',
        if (restaurantId != null) 'restaurant_id': restaurantId,
        if (before != null) 'before': before,
      }) as Map<String, dynamic>;
      final page = (j['logs'] as List? ?? const []).cast<Map<String, dynamic>>();
      out.addAll(page);
      final next = j['next_cursor'] as String?;
      if (j['has_more'] != true || page.isEmpty || next == null || next == before) break;
      before = next;
    }
    return out;
  }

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
