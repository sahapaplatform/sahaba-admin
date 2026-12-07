import '../../../core/core.dart';

/// طلبات الإعلانات اللى المتاجر بعتتها ومستنية قرار من الأدمن.
/// المصدر: GET admin/ads/campaigns?status=pending ({campaigns:[...]}).
/// الموافقة بتمشى على مسار التحصيل الموجود (POST admin/ads/fund)، والرفض
/// على `POST admin/ads/campaigns/<id>/reject` — لو الـroute لسه مش منشور
/// السيرفر بيرجّع خطأ والشاشة بتعرضه زى ما هو، من غير ما تفترض إن الطلب اترفض.
abstract class AdsRequestsRepo {
  Future<List<Map<String, dynamic>>> pending();

  Future<void> approve({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  });

  Future<void> reject({required String campaignId, String reason});
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiAdsRequestsRepo implements AdsRequestsRepo {
  const ApiAdsRequestsRepo();

  @override
  Future<List<Map<String, dynamic>>> pending() async {
    final j = await Api.i.get('ads/campaigns', query: {'status': 'pending'});
    final l = (j is Map) ? j['campaigns'] : null;
    return (l is List)
        ? l.cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];
  }

  @override
  Future<void> approve({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  }) async {
    await Api.i.post('ads/fund', {
      'campaign_id': campaignId,
      'amount': amount,
      'ref': ref,
      if (paidOn != null && paidOn.isNotEmpty) 'paid_on': paidOn,
    });
  }

  @override
  Future<void> reject({
    required String campaignId,
    String reason = '',
  }) async {
    await Api.i.post('ads/campaigns/$campaignId/reject', {'reason': reason});
  }
}
