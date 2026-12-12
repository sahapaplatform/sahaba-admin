import '../../../core/network/api.dart';

/// الواجهة اللى نافذة عهدة المندوب بتتكلم بيها مع البيانات.
abstract class CourierLedgerRepo {
  Future<dynamic> ledger(String courierId);
  /// [reason] و[reference] إجباريين على السيرفر (api v287): السبب ١٠ حروف
  /// على الأقل، والمرجع ٣ حروف على الأقل.
  Future<void> addEntry(
    String courierId, {
    required String type,
    required num amount,
    required String reason,
    required String reference,
  });
  void clearCache();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiCourierLedgerRepo implements CourierLedgerRepo {
  const ApiCourierLedgerRepo();

  @override
  Future<dynamic> ledger(String courierId) =>
      Api.i.get('couriers/$courierId/ledger');

  @override
  Future<void> addEntry(
    String courierId, {
    required String type,
    required num amount,
    required String reason,
    required String reference,
  }) async {
    await Api.i.post('couriers/$courierId/entries', {
      'type': type,
      'amount': amount,
      'reason': reason,
      'reference': reference,
    });
  }

  @override
  void clearCache() => Api.i.clearCache();
}
