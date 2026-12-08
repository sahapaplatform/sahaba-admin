import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/ads/data/ads_api.dart';
import 'package:sahaba_admin/features/ads/domain/ads_repo.dart';
import 'package:sahaba_admin/features/ads/state/ads_cubit.dart';

class _FakeRepo implements AdsRepo {
  final List<String?> statusCalls = [];
  _FakeRepo({this.failWrites = false});
  final bool failWrites;
  final funds = <({String id, num amount, String ref, String? paidOn})>[];
  final refunds = <({String id, num amount, String ref, String reason})>[];
  final created = <({String rid, String? cid, int days})>[];
  final ledgerCalls = <String?>[];
  int campaignsCalls = 0;

  void _maybeFail() {
    if (failWrites) throw ApiException('SETTLEMENT_EXCEEDS_BALANCE', 409);
  }

  @override
  Future<List<Map<String, dynamic>>> stores() async => [
        {'id': 'r1', 'name': 'برجر هاوس'},
      ];

  @override
  Future<List<Map<String, dynamic>>> categories() async => [
        {'id': 'c1', 'name_ar': 'مطاعم'},
      ];

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) async {
    campaignsCalls++;
    statusCalls.add(status);
    return [
      {'id': 'cp1', 'status': 'active', 'total_amount': 450, 'campaign_balance': 300},
    ];
  }

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({String? campaignId}) async {
    ledgerCalls.add(campaignId);
    return (entries: <Map<String, dynamic>>[], balance: 300);
  }

  @override
  Future<AdsLedgerPageData> ledgerPage({
    String? campaignId,
    int limit = 500,
    String? before,
  }) async {
    final r = await ledger(campaignId: campaignId);
    return AdsLedgerPageData(r.entries, balance: r.balance);
  }


  @override
  Future<Map<String, dynamic>> config() async => {'daily_price': 150};

  @override
  Future<void> createCampaign({required String restaurantId, required String? categoryId, required int days}) async {
    _maybeFail();
    created.add((rid: restaurantId, cid: categoryId, days: days));
  }

  @override
  Future<void> fund({required String campaignId, required num amount, required String ref, String? paidOn}) async {
    _maybeFail();
    funds.add((id: campaignId, amount: amount, ref: ref, paidOn: paidOn));
  }

  @override
  Future<void> refund({required String campaignId, required num amount, required String ref, required String reason}) async {
    _maybeFail();
    refunds.add((id: campaignId, amount: amount, ref: ref, reason: reason));
  }
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  test('الفتح: بيحمّل الحملات والدفتر والإعدادات والمتاجر', () async {
    final repo = _FakeRepo();
    final c = AdsCubit(repo: repo);
    await _settle();
    expect(await c.state.campaigns!, hasLength(1));
    expect(await c.state.config!, containsPair('daily_price', 150));
    expect(c.state.stores.single['name'], 'برجر هاوس');
    expect(c.state.categories.single['name_ar'], 'مطاعم');
    expect(repo.campaignsCalls, 1);
  });

  test('التحصيل بيرجع kCollectionLogged وبيعيد تحميل التابات', () async {
    final repo = _FakeRepo();
    final c = AdsCubit(repo: repo);
    await _settle();
    final res = await c.fund(campaignId: 'cp1', amount: 150, ref: 'TRX-9');
    expect(res, (kCollectionLogged, false));
    expect(repo.funds.single.ref, 'TRX-9');
    expect(repo.campaignsCalls, 2, reason: 'بعد أى كتابة الشاشة بتجيب الأرقام من جديد');
  });

  test('الاسترداد بيتبعت بالمبلغ والمرجع والسبب', () async {
    final repo = _FakeRepo();
    final c = AdsCubit(repo: repo);
    await _settle();
    expect(await c.refund(campaignId: 'cp1', amount: 100, ref: 'R-1', reason: 'إيقاف'), (kRefundLogged, false));
    expect(repo.refunds.single.reason, 'إيقاف');
  });

  test('حملة جديدة بترجع kCampaignCreated وبتبعت المتجر والتصنيف والأيام', () async {
    final repo = _FakeRepo();
    final c = AdsCubit(repo: repo);
    await _settle();
    expect(await c.createCampaign(restaurantId: 'r1', categoryId: 'c1', days: 3), (kCampaignCreated, false));
    expect(repo.created.single.days, 3);
  });

  test('خطأ السيرفر بيرجع رسالته ومش بيرمي، ومش بيعيد التحميل', () async {
    final repo = _FakeRepo(failWrites: true);
    final c = AdsCubit(repo: repo);
    await _settle();
    final res = await c.fund(campaignId: 'cp1', amount: 999, ref: 'X');
    expect(res.$2, isTrue);
    expect(res.$1, contains('التسوية'));
    expect(repo.campaignsCalls, 1);
  });

  test('دفتر حملة واحدة بيتقرا بالـid', () async {
    final repo = _FakeRepo();
    final c = AdsCubit(repo: repo);
    await _settle();
    final r = await c.campaignLedger('cp1');
    expect(r.balance, 300);
    expect(repo.ledgerCalls.last, 'cp1');
  });
  test('الفلتر: بيطلب الحملات بالحالة، وreload بيفضل على نفس الحالة', () async {
    final repo = _FakeRepo();
    final cubit = AdsCubit(repo: repo);
    await cubit.state.campaigns;
    cubit.setFilter('rejected');
    expect(cubit.state.statusFilter, 'rejected');
    await cubit.state.campaigns;
    expect(repo.statusCalls.last, 'rejected');
    cubit.reload();
    await cubit.state.campaigns;
    expect(repo.statusCalls.last, 'rejected');
    cubit.setFilter(null);
    expect(cubit.state.statusFilter, isNull);
    await cubit.state.campaigns;
    expect(repo.statusCalls.last, isNull);
  });

}
