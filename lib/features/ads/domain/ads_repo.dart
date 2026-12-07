import '../data/ads_api.dart';

/// الواجهة اللى شاشة الإعلانات بتتكلم بيها مع الـAPI.
/// كل الأرقام (إجمالى الحملة، المتبقى، الرصيد) جاية من السيرفر زى ما هى.
abstract class AdsRepo {
  Future<List<Map<String, dynamic>>> stores();
  Future<List<Map<String, dynamic>>> categories();

  Future<List<Map<String, dynamic>>> campaigns({String? status});
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({
    String? campaignId,
  });
  Future<Map<String, dynamic>> config();

  Future<void> createCampaign({
    required String restaurantId,
    required String? categoryId,
    required int days,
  });
  Future<void> fund({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  });
  Future<void> refund({
    required String campaignId,
    required num amount,
    required String ref,
    required String reason,
  });
}

/// التنفيذ الحقيقى فوق AdsApi (اللى بيتكلم مع Api.i).
class ApiAdsRepo implements AdsRepo {
  const ApiAdsRepo();

  @override
  Future<List<Map<String, dynamic>>> stores() =>
      AdsApi.i.selfList('restaurants');

  @override
  Future<List<Map<String, dynamic>>> categories() =>
      AdsApi.i.selfList('food-categories');

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) =>
      AdsApi.i.campaigns(status: status);

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({
    String? campaignId,
  }) => AdsApi.i.ledger(campaignId: campaignId);

  @override
  Future<Map<String, dynamic>> config() => AdsApi.i.config();

  @override
  Future<void> createCampaign({
    required String restaurantId,
    required String? categoryId,
    required int days,
  }) => AdsApi.i.createCampaign(
    restaurantId: restaurantId,
    categoryId: categoryId,
    days: days,
  );

  @override
  Future<void> fund({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  }) => AdsApi.i.fund(
    campaignId: campaignId,
    amount: amount,
    ref: ref,
    paidOn: paidOn,
  );

  @override
  Future<void> refund({
    required String campaignId,
    required num amount,
    required String ref,
    required String reason,
  }) => AdsApi.i.refund(
    campaignId: campaignId,
    amount: amount,
    ref: ref,
    reason: reason,
  );
}
