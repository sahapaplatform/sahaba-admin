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

  @override
  void clearCache() => Api.i.clearCache();
}
