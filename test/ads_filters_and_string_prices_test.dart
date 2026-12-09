import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/ads/domain/ads_repo.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_page.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_prices_page.dart';

import 'ads_prices_fakes.dart';

/// fake للحملات: بيرجّع الحالات اللي الـAPI بيرجّعها فعلاً (cancelled وpaused
/// كانوا مش موجودين في أي تاب ولا في ترجمة الحالة).
class _FakeAdsRepo implements AdsRepo {
  @override
  Future<AdsLedgerPageData> ledgerPage({String? campaignId, int limit = 500, String? before}) async {
    final r = await ledger(campaignId: campaignId);
    return AdsLedgerPageData(r.entries, balance: r.balance);
  }

  @override
  Future<List<Map<String, dynamic>>> stores() async => [
        {'id': 'r1', 'name': 'متجر شغال'},
        {'id': 'r2', 'name': 'متجر ملغي'},
        {'id': 'r3', 'name': 'متجر موقوف'},
      ];

  @override
  Future<List<Map<String, dynamic>>> categories() async => [
        {'id': 'c1', 'name_ar': 'مطاعم'},
      ];

  static const all = [
    {'id': 'cp1', 'restaurant_name': 'متجر شغال', 'category_name': 'مطاعم', 'status': 'active', 'days_used': 1, 'days_purchased': 3, 'total_amount': 450, 'campaign_balance': 300},
    {'id': 'cp2', 'restaurant_name': 'متجر ملغي', 'category_name': 'مطاعم', 'status': 'cancelled', 'days_used': 0, 'days_purchased': 3, 'total_amount': 120, 'campaign_balance': 0},
    {'id': 'cp3', 'restaurant_name': 'متجر موقوف', 'category_name': 'مطاعم', 'status': 'paused', 'days_used': 1, 'days_purchased': 10, 'total_amount': 150, 'campaign_balance': 0},
  ];

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) async => status == null
      ? all.map((c) => Map<String, dynamic>.from(c)).toList()
      : all.where((c) => c['status'] == status).map((c) => Map<String, dynamic>.from(c)).toList();

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({String? campaignId}) async => (
        entries: [
          {'kind': 'fund', 'amount': 450, 'ref': 'TRX-1', 'created_at': '2026-12-06T10:00:00Z'},
        ],
        balance: 300,
      );

  @override
  Future<Map<String, dynamic>> config() async => {'daily_price': 150, 'min_days': 3};

  @override
  Future<void> createCampaign({required String restaurantId, required String? categoryId, required int days}) async {}

  @override
  Future<void> fund({required String campaignId, required num amount, required String ref, String? paidOn}) async {}

  @override
  Future<void> refund({required String campaignId, required num amount, required String ref, required String reason}) async {}
}

Future<void> _openAds(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1100, 760));
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(fontFamily: 'Cairo'),
    home: Scaffold(body: AdsPage(repo: _FakeAdsRepo())),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _end(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  group('فلتر الحملات', () {
    testWidgets('فيه تاب «ملغية» وتاب «موقوفة»', (tester) async {
      await _openAds(tester);
      // «ملغية» بتظهر كمان كبادج على كارت الحملة الملغية، فبندور على الشيب نفسه.
      expect(find.widgetWithText(ChoiceChip, kAdsFilterCancelled), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, kAdsFilterPaused), findsOneWidget);
      await _end(tester);
    });

    testWidgets('تاب «ملغية» بيفلتر الحملات الملغية بس', (tester) async {
      await _openAds(tester);
      expect(find.text('متجر شغال'), findsWidgets);

      await tester.tap(find.widgetWithText(ChoiceChip, kAdsFilterCancelled));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('متجر ملغي'), findsWidgets);
      expect(find.text('متجر شغال'), findsNothing);
      await _end(tester);
    });

    testWidgets('الحملة الموقوفة بتظهر بكلمة عربي مش paused', (tester) async {
      await _openAds(tester);
      expect(find.text(kSuspended), findsWidgets);
      expect(find.text('paused'), findsNothing);
      await _end(tester);
    });
  });

  group('أسعار الإعلانات بأرقام نصية', () {
    testWidgets('السعر الفعّال بيظهر رقم حتى لو الـAPI رجّعه نص', (tester) async {
      final repo = FakeAdsPricesRepo(data: {
        'daily_price': '15.00',
        'all_daily_price': '40.00',
        'min_days': 3,
        'categories': [
          {'category_id': 'c1', 'name_ar': 'برجر', 'daily_price': '15.00', 'has_own_price': true, 'effective_price': '15.00'},
        ],
      });
      await tester.binding.setSurfaceSize(const Size(900, 900));
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(fontFamily: 'Cairo'),
        home: Scaffold(body: AdsPricesPage(repo: repo)),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // الخانة فيها 15 (كانت فاضية) والوصف بيقول السعر الفعّال 15 (كان «افتراضى»).
      expect(find.text('15'), findsWidgets);
      expect(find.textContaining('$kAdsEffective: 15 ج.م'), findsWidgets);
      expect(find.text('40'), findsWidgets);
      await _end(tester);
    });
  });
}
