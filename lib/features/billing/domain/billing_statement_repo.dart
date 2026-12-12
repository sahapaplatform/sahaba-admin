import '../../../core/core.dart';

/// الواجهة اللى كشف حساب المتجر بيتكلم بيها مع الـAPI.
abstract class BillingStatementRepo {
  /// GET billing?restaurant_id=...&schema=v2
  ///
  /// v2 هي التعريف المعتمد للمستحقات: فيها `merchant_due` (ورصيد الإعلانات
  /// والكوبونات). v1 كانت بتنقص قيد الإعلانات فالصافي يطلع غلط بـ٨٠ على المتجر #11.
  Future<Map<String, dynamic>> statement(String restaurantId);

  /// POST billing/entries/:id/settle — بيسدّد صف تسوية موجود (دفعة + قيد مقابل في دفتر المتجر).
  Future<void> settle({
    required String entryId,
    required String method,
    required String reference,
    String? paidAt,
  });

  /// POST billing/settle أو billing/adjust.
  Future<void> record({
    required bool settle,
    required String restaurantId,
    required num amount,
    required String note,
  });
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiBillingStatementRepo implements BillingStatementRepo {
  const ApiBillingStatementRepo();

  @override
  Future<Map<String, dynamic>> statement(String restaurantId) async =>
      await Api.i.get('billing', query: {
        'restaurant_id': restaurantId,
        'schema': 'v2',
      }) as Map<String, dynamic>;

  @override
  Future<void> record({
    required bool settle,
    required String restaurantId,
    required num amount,
    required String note,
  }) async {
    await Api.i.post(settle ? 'billing/settle' : 'billing/adjust', {
      'restaurant_id': restaurantId,
      'amount': amount,
      'note': note,
    });
  }

  @override
  Future<void> settle({
    required String entryId,
    required String method,
    required String reference,
    String? paidAt,
  }) async {
    await Api.i.post('billing/entries/$entryId/settle', {
      'method': method,
      'reference': reference,
      if (paidAt != null && paidAt.trim().isNotEmpty) 'paid_at': paidAt.trim(),
    });
  }

  @override
  void clearCache() => Api.i.clearCache();
}
