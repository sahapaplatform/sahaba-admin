import '../../../core/network/api.dart';

/// الواجهة اللى نافذة عهدة المندوب بتتكلم بيها مع البيانات.
abstract class CourierLedgerRepo {
  Future<dynamic> ledger(String courierId);
  Future<void> addEntry(
    String courierId, {
    required String type,
    required num amount,
    required String note,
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
    required String note,
  }) async {
    await Api.i.post('couriers/$courierId/entries', {
      'type': type,
      'amount': amount,
      'note': note,
    });
  }

  @override
  void clearCache() => Api.i.clearCache();
}
