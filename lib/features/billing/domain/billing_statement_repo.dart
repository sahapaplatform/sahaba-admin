import '../../../core/core.dart';

/// الواجهة اللى كشف حساب المتجر بيتكلم بيها مع الـAPI.
abstract class BillingStatementRepo {
  /// GET billing?restaurant_id=...
  Future<Map<String, dynamic>> statement(String restaurantId);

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
      await Api.i.get('billing', query: {'restaurant_id': restaurantId})
          as Map<String, dynamic>;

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
  void clearCache() => Api.i.clearCache();
}
