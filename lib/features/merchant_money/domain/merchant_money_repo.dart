import '../../../core/network/api.dart';

/// حركة فلوس مسجّلة بين التاجر والمنصة — للقراءة بس.
typedef MerchantMovement = ({
  String id,
  String direction,
  num amount,
  String method,
  String reference,
  String paidAt,
  String note,
  String createdBy,
});

/// حركات المتجر + إجماليين اتجاهين منفصلين (مفيش صافي هنا — الصافي في كارت المتجر).
typedef MerchantMoneyPage = ({
  List<MerchantMovement> movements,
  num toSahaba,
  num toMerchant,
});

/// الدفتر: قراءة من `admin/billing/payments`، وكتابة على `admin/merchants/:id/payments`
/// و`admin/merchants/:id/carry`. **مفيش update ولا delete** — الدفتر مش بيتعدّل،
/// وأي تصحيح بيبقى حركة جديدة في الاتجاه المعاكس.
abstract class MerchantMoneyRepo {
  Future<MerchantMoneyPage> load(String restaurantId);
  Future<String> recordPayment({
    required String restaurantId,
    required String direction,
    required num amount,
    required String method,
    required String reference,
    String? paidAt,
    String? note,
  });
  Future<String> recordCarry({
    required String restaurantId,
    required num amount,
    required String periodMonth,
    String? note,
  });
  void clearCache();
}

class ApiMerchantMoneyRepo implements MerchantMoneyRepo {
  const ApiMerchantMoneyRepo();

  @override
  Future<MerchantMoneyPage> load(String restaurantId) async {
    final j = await Api.i.get('billing/payments',
        query: {'restaurant_id': restaurantId, 'limit': '100'}) as Map;
    final rows = (j['payments'] as List).cast<Map>();
    final t = (j['totals'] as Map?) ?? const {};
    return (
      movements: [
        for (final r in rows)
          (
            id: '${r['id']}',
            direction: '${r['direction']}',
            amount: (r['amount'] as num?) ?? 0,
            method: '${r['method']}',
            reference: '${r['reference']}',
            paidAt: '${r['paid_at']}',
            note: '${r['note'] ?? ''}',
            createdBy: '${r['created_by'] ?? ''}',
          ),
      ],
      toSahaba: (t['to_sahaba'] as num?) ?? 0,
      toMerchant: (t['to_merchant'] as num?) ?? 0,
    );
  }

  @override
  Future<String> recordPayment({
    required String restaurantId,
    required String direction,
    required num amount,
    required String method,
    required String reference,
    String? paidAt,
    String? note,
  }) async {
    final j = await Api.i.post('merchants/$restaurantId/payments', {
      'direction': direction,
      'amount': amount,
      'method': method,
      'reference': reference,
      if (paidAt != null && paidAt.isNotEmpty) 'paid_at': paidAt,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    }) as Map;
    return '${j['id'] ?? ''}';
  }

  @override
  Future<String> recordCarry({
    required String restaurantId,
    required num amount,
    required String periodMonth,
    String? note,
  }) async {
    final j = await Api.i.post('merchants/$restaurantId/carry', {
      'amount': amount,
      'period_month': periodMonth,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    }) as Map;
    return '${j['id'] ?? ''}';
  }

  @override
  void clearCache() => Api.i.clearCache();
}
