import '../../../core/network/api.dart';

/// قسم الإعلانات: عميل الـAPI بس. كل الأرقام (إجمالى الحملة، المتبقى، الرصيد)
/// جاية من السيرفر زى ما هى — مفيش أى حساب فى الواجهة.
/// صفحة من دفتر الإعلانات: القيود + الرصيد + العدد الكلي + مؤشر الصفحة اللي بعدها.
class AdsLedgerPageData {
  const AdsLedgerPageData(
    this.entries, {
    this.balance,
    this.total,
    this.hasMore = false,
    this.nextCursor,
  });

  final List<Map<String, dynamic>> entries;
  final num? balance;
  final int? total;
  final bool hasMore;

  /// `<created_at>|<id>` — بيتبعت زي ما هو في `before` للصفحة اللي بعدها.
  final String? nextCursor;
}

class AdsApi {
  AdsApi._();
  static final AdsApi i = AdsApi._();

  /// قراءة قايمة عادية (متاجر/تصنيفات) بنفس عميل الـAPI.
  Future<List<Map<String, dynamic>>> selfList(String path) => Api.i.list(path);

  Future<List<Map<String, dynamic>>> campaigns({
    String? status,
    String? restaurantId,
  }) async {
    final q = <String, String>{};
    if (status != null && status.isNotEmpty) q['status'] = status;
    if (restaurantId != null && restaurantId.isNotEmpty) {
      q['restaurant_id'] = restaurantId;
    }
    final j = await Api.i.get('ads/campaigns', query: q.isEmpty ? null : q);
    final l = (j is Map) ? j['campaigns'] : null;
    return (l is List)
        ? l.cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];
  }

  /// [categoryId] فاضى = حملة «كل التصنيفات» (بتظهر فى كل البلوكات، مش جوه تصنيف واحد).
  Future<Map<String, dynamic>> createCampaign({
    required String restaurantId,
    required String? categoryId,
    required int days,
  }) async {
    final j = await Api.i.post('ads/campaigns', {
      'restaurant_id': restaurantId,
      'category_id': categoryId,
      'days': days,
    });
    return (j is Map && j['campaign'] is Map)
        ? (j['campaign'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
  }

  /// تأكيد التحصيل: المرجع إجبارى على السيرفر كمان، والدالة بترفض من غيره.
  Future<Map<String, dynamic>> fund({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  }) async {
    final j = await Api.i.post('ads/fund', {
      'campaign_id': campaignId,
      'amount': amount,
      'ref': ref,
      if (paidOn != null && paidOn.isNotEmpty) 'paid_on': paidOn,
    });
    return (j is Map && j['campaign'] is Map)
        ? (j['campaign'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
  }

  /// استرداد: قيد عكسى بمرجع وسبب. السيرفر بيرفض أى مبلغ أكبر من المتبقى.
  Future<void> refund({
    required String campaignId,
    required num amount,
    required String ref,
    required String reason,
  }) => Api.i.post('ads/refund', {
    'campaign_id': campaignId,
    'amount': amount,
    'ref': ref,
    'reason': reason,
  });

  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({
    String? campaignId,
    String? restaurantId,
  }) async {
    final q = <String, String>{};
    if (campaignId != null && campaignId.isNotEmpty) {
      q['campaign_id'] = campaignId;
    }
    if (restaurantId != null && restaurantId.isNotEmpty) {
      q['restaurant_id'] = restaurantId;
    }
    final j = await Api.i.get('ads/ledger', query: q.isEmpty ? null : q);
    final e = (j is Map) ? j['entries'] : null;
    final b = (j is Map) ? j['balance'] : null;
    return (
      entries: (e is List)
          ? e.cast<Map<String, dynamic>>()
          : <Map<String, dynamic>>[],
      balance: (b is num) ? b : null,
    );
  }

  /// صفحة من دفتر الإعلانات + مؤشرها (نفس شكل admin/payments: `before` = `<created_at>|<id>`).
  Future<AdsLedgerPageData> ledgerPage({
    String? campaignId,
    String? restaurantId,
    int limit = 500,
    String? before,
  }) async {
    final q = <String, String>{'limit': '$limit'};
    if (campaignId != null && campaignId.isNotEmpty) {
      q['campaign_id'] = campaignId;
    }
    if (restaurantId != null && restaurantId.isNotEmpty) {
      q['restaurant_id'] = restaurantId;
    }
    if (before != null && before.isNotEmpty) {
      q['before'] = before;
    }
    final j = await Api.i.get('ads/ledger', query: q);
    final e = (j is Map) ? j['entries'] : null;
    final b = (j is Map) ? j['balance'] : null;
    final next = (j is Map) ? j['next_cursor'] as String? : null;
    return AdsLedgerPageData(
      (e is List) ? e.cast<Map<String, dynamic>>() : <Map<String, dynamic>>[],
      balance: (b is num) ? b : null,
      total: (j is Map) ? (j['total'] as num?)?.toInt() : null,
      nextCursor: next,
    );
  }

  Future<Map<String, dynamic>> config() async {
    final j = await Api.i.get('ads/config');
    return (j is Map) ? j.cast<String, dynamic>() : <String, dynamic>{};
  }
}
