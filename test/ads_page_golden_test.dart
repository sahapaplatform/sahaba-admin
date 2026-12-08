import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/ads/data/ads_api.dart';
import 'package:sahaba_admin/features/ads/domain/ads_repo.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements AdsRepo {
  @override
  Future<List<Map<String, dynamic>>> stores() async => [
        {'id': 'r1', 'name': 'برجر هاوس'},
        {'id': 'r2', 'name': 'كشري التحرير'},
      ];

  @override
  Future<List<Map<String, dynamic>>> categories() async => [
        {'id': 'c1', 'name_ar': 'مطاعم'},
        {'id': 'c2', 'name_ar': 'حلويات'},
      ];

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) async {
    final all = [
      {'id': 'cp1', 'restaurant_name': 'برجر هاوس', 'category_name': 'مطاعم', 'status': 'active', 'days_used': 1, 'days_purchased': 3, 'total_amount': 450, 'campaign_balance': 300},
      {'id': 'cp2', 'restaurant_name': 'كشري التحرير', 'category_name': 'مطاعم', 'status': 'pending', 'days_used': 3, 'days_purchased': 3, 'total_amount': 450, 'campaign_balance': 0},
    ];
    return status == null
        ? all
        : all.where((c) => c['status'] == status).toList();
  }

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({String? campaignId}) async => (
        entries: [
          {'kind': 'fund', 'amount': 450, 'ref': 'TRX-1', 'created_at': '2026-12-06T10:00:00Z'},
          {'kind': 'refund', 'amount': 150, 'ref': 'TRX-2', 'reason': 'إيقاف مبكر', 'created_at': '2026-12-07T09:00:00Z'},
        ],
        balance: 300,
      );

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
  Future<Map<String, dynamic>> config() async => {'daily_price': 150, 'min_days': 3, 'stores_with_own_price': 2};

  @override
  Future<void> createCampaign({required String restaurantId, required String? categoryId, required int days}) async {}

  @override
  Future<void> fund({required String campaignId, required num amount, required String ref, String? paidOn}) async {}

  @override
  Future<void> refund({required String campaignId, required num amount, required String ref, required String reason}) async {}
}

void main() {
  testWidgets('شاشة الإعلانات — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 760));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: AdsPage(repo: _FakeRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/ads_page.png'));
  });
}
