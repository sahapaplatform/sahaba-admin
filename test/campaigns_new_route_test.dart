import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/app/routes.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/ads/data/ads_api.dart';
import 'package:sahaba_admin/features/ads/domain/ads_repo.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_page.dart';

class _FakeRepo implements AdsRepo {
  @override
  Future<List<Map<String, dynamic>>> stores() async => [
        {'id': 'r1', 'name': 'برجر هاوس'},
      ];

  @override
  Future<List<Map<String, dynamic>>> categories() async => [
        {'id': 'c1', 'name_ar': 'مطاعم'},
      ];

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) async => [];

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({String? campaignId}) async =>
      (entries: <Map<String, dynamic>>[], balance: null);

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
  Future<Map<String, dynamic>> config() async => {'daily_price': 150, 'min_days': 3};

  @override
  Future<void> createCampaign({required String restaurantId, required String? categoryId, required int days}) async {}

  @override
  Future<void> fund({required String campaignId, required num amount, required String ref, String? paidOn}) async {}

  @override
  Future<void> refund({required String campaignId, required num amount, required String ref, required String reason}) async {}
}

Future<void> _pump(WidgetTester tester, {required bool openNew}) async {
  await tester.binding.setSurfaceSize(const Size(1100, 760));
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(fontFamily: 'Cairo'),
    home: Scaffold(body: AdsPage(repo: _FakeRepo(), openNew: openNew)),
  ));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  test('رابط campaigns بيودّي على شاشة الإعلانات', () {
    expect(isNewCampaignPath('campaigns'), isTrue);
    expect(routeIndexForPath('campaigns'), routeIndex('ads'));
    // الشاشات العادية زي ما هي، وأي مسار مش معروف بيرجع للنظرة العامة.
    expect(routeIndexForPath('restaurants'), routeIndex('restaurants'));
    expect(routeIndexForPath('campaigns-new'), 0);
    expect(routeIndexForPath(null), 0);
    expect(routeIndexForPath('stores'), routeIndex('restaurants'));
  });

  testWidgets('/campaigns/new بيفتح حوار حملة جديدة', (tester) async {
    await _pump(tester, openNew: true);
    // زرار «إنشاء» بتاع الحوار — مش موجود في الشاشة العادية.
    expect(find.text(kCreate), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('من غير الرابط مفيش حوار بيفتح لوحده', (tester) async {
    await _pump(tester, openNew: false);
    expect(find.text(kCreate), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
