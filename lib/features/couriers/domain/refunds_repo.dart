import '../../../core/network/api.dart';

/// صفحة من سجل الاستردادات: الصفوف + العدد الكلي + هل فيه أقدم + مؤشر الصفحة اللي بعدها.
class RefundsPageData {
  const RefundsPageData(this.rows, {this.total, this.hasMore = false, this.nextCursor});

  final List<Map<String, dynamic>> rows;

  /// العدد الكلي (مش للي فاضل بعد الـcursor).
  final int? total;
  final bool hasMore;

  /// `<created_at>|<id>` — بيتبعت زي ما هو في `before` للصفحة اللي بعدها.
  final String? nextCursor;
}

/// الواجهة اللى شاشة الاستردادات بتتكلم بيها مع البيانات.
abstract class RefundsRepo {
  Future<List<Map<String, dynamic>>> list();
  Future<void> retry(String id);
  void clearCache();

  /// صفحة واحدة + مؤشرها. `before` = `next_cursor` اللي رجع من الصفحة اللي قبله
  /// (`<created_at>|<id>`)، فالترتيب `created_at desc, id desc` من غير تكرار ولا فقد.
  ///
  /// الافتراضي بيرجّع `list()` كصفحة واحدة (مفيش أقدم)، فالـfakes القديمة تفضل شغالة.
  Future<RefundsPageData> page({int limit = 100, String? before}) async =>
      RefundsPageData(await list());
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiRefundsRepo implements RefundsRepo {
  const ApiRefundsRepo();

  @override
  Future<List<Map<String, dynamic>>> list() async => (await page()).rows;

  @override
  Future<RefundsPageData> page({int limit = 100, String? before}) async {
    final j = await Api.i.get('refunds', query: {
      'limit': '$limit',
      'before': ?before,
    }) as Map;
    final next = j['next_cursor'] as String?;
    return RefundsPageData(
      ((j['refunds'] as List?) ?? const []).cast<Map<String, dynamic>>(),
      total: (j['total'] as num?)?.toInt(),
      hasMore: next != null,
      nextCursor: next,
    );
  }

  @override
  Future<void> retry(String id) async {
    await Api.i.post('refunds/$id/retry', {});
  }

  @override
  void clearCache() => Api.i.clearCache();
}
