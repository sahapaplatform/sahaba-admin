import '../../../core/network/api.dart';

/// الواجهة اللى سجل المدفوعات بيتكلم بيها مع البيانات.
///
/// GET admin/payments بيرجّع object مش array: `{review_count, payments: [...]}`.
/// review_count بعدد كل الدفعات اللى تحت المراجعة على المنصة (مش المتجر المختار)،
/// و`restaurant_id` فلتر اختيارى.
abstract class PaymentsRepo {
  Future<List<Map<String, dynamic>>> restaurants();
  Future<({int reviewCount, List<Map<String, dynamic>> rows})> payments({String? restaurantId});

  /// استرداد دفعة تحت المراجعة: POST admin/payments/:id/refund.
  Future<void> refund(String id);
  void clearCache();
}

/// التنفيذ الحقيقي فوق Api.i.
class ApiPaymentsRepo implements PaymentsRepo {
  const ApiPaymentsRepo();

  @override
  Future<List<Map<String, dynamic>>> restaurants() => Api.i.list('restaurants');

  @override
  Future<({int reviewCount, List<Map<String, dynamic>> rows})> payments({String? restaurantId}) async {
    final j = await Api.i.get('payments', query: {'restaurant_id': ?restaurantId}) as Map;
    return (
      reviewCount: (j['review_count'] as num?)?.toInt() ?? 0,
      rows: ((j['payments'] as List?) ?? const []).cast<Map<String, dynamic>>(),
    );
  }

  @override
  Future<void> refund(String id) async {
    await Api.i.post('payments/$id/refund', const {});
  }

  @override
  void clearCache() => Api.i.clearCache();
}
