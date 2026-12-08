import '../../../core/network/api.dart';

/// صفحة من سجل المدفوعات: الصفوف + عدّاد «تحتاج مراجعة» + هل فيه أقدم + مؤشر الصفحة اللي بعدها.
class PaymentsPageData {
  const PaymentsPageData(this.rows,
      {this.reviewCount = 0, this.total, this.hasMore = false, this.nextCursor});
  final List<Map<String, dynamic>> rows;
  final int reviewCount;

  /// العدد الكلي للفلتر (مش للي فاضل بعد الـcursor).
  final int? total;
  final bool hasMore;
  final String? nextCursor;
}

/// الواجهة اللى سجل المدفوعات بيتكلم بيها مع البيانات.
///
/// GET admin/payments بيرجّع object مش array: `{review_count, payments: [...], total, next_cursor}`.
/// review_count بعدد كل الدفعات اللى تحت المراجعة على المنصة (مش المتجر المختار)،
/// و`restaurant_id` فلتر اختيارى.
abstract class PaymentsRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<({int reviewCount, List<Map<String, dynamic>> rows})> payments({String? restaurantId});

  /// صفحة واحدة + مؤشرها. `before` = `next_cursor` اللي رجع من الصفحة اللي قبله
  /// (`<created_at>|<id>`)، فالترتيب `created_at desc, id desc` من غير تكرار ولا فقد.
  Future<PaymentsPageData> paymentsPage({int limit, String? before, String? restaurantId});

  /// استرداد دفعة تحت المراجعة: POST admin/payments/:id/refund.
  ///
  /// [fundedBy] إجبارى على السيرفر (`store` أو `sahaba`): مين اللي هيتحمّل المبلغ.
  /// بيرجّع جسم الرد لأنه فيه `order_untouched` اللي بيطمّن إن الأوردر ماتغيّرش.
  Future<Map<String, dynamic>> refund(String id, {required String fundedBy});
  void clearCache();
}

/// التنفيذ الحقيقي فوق Api.i.
class ApiPaymentsRepo implements PaymentsRepo {
  const ApiPaymentsRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<({int reviewCount, List<Map<String, dynamic>> rows})> payments({String? restaurantId}) async {
    final p = await paymentsPage(restaurantId: restaurantId);
    return (reviewCount: p.reviewCount, rows: p.rows);
  }

  @override
  Future<PaymentsPageData> paymentsPage({int limit = 100, String? before, String? restaurantId}) async {
    final j = await Api.i.get('payments', query: {
      'limit': '$limit',
      'before': ?before,
      'restaurant_id': ?restaurantId,
    }) as Map;
    final next = j['next_cursor'] as String?;
    return PaymentsPageData(
      ((j['payments'] as List?) ?? const []).cast<Map<String, dynamic>>(),
      reviewCount: (j['review_count'] as num?)?.toInt() ?? 0,
      total: (j['total'] as num?)?.toInt(),
      hasMore: next != null,
      nextCursor: next,
    );
  }

  @override
  Future<Map<String, dynamic>> refund(String id, {required String fundedBy}) async {
    final j = await Api.i.post('payments/$id/refund', {'funded_by': fundedBy});
    return j is Map ? j.cast<String, dynamic>() : const {};
  }

  @override
  void clearCache() => Api.i.clearCache();
}
