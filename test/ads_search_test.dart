import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/ads/data/ads_api.dart';
import 'package:sahaba_admin/features/ads/domain/ads_repo.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_page.dart';

/// بحث تبويب الحملات فى الإعلانات: بيدوّر باسم المتجر ورقمه وتليفون صاحبه،
/// ولو مفيش نتيجة بيقول رسالة بدل قايمة فاضية ساكتة.
class _FakeRepo implements AdsRepo {
  @override
  Future<List<Map<String, dynamic>>> stores() async => [
    {'id': 'r1', 'short_no': 7, 'name': 'برجر هاوس', 'phone': '01001112223'},
    {'id': 'r2', 'short_no': 9, 'name': 'كشري التحرير', 'phone': '01119876543'},
  ];

  @override
  Future<List<Map<String, dynamic>>> categories() async => [
    {'id': 'c1', 'name_ar': 'مطاعم'},
  ];

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) async => [
    {
      'id': 'cp1',
      'restaurant_id': 'r1',
      'restaurant_name': 'برجر هاوس',
      'category_name': 'مطاعم',
      'status': 'active',
      'days_used': 1,
      'days_purchased': 3,
      'total_amount': 450,
      'campaign_balance': 300,
    },
    {
      'id': 'cp2',
      'restaurant_id': 'r2',
      'restaurant_name': 'كشري التحرير',
      'category_name': 'مطاعم',
      'status': 'pending',
      'days_used': 3,
      'days_purchased': 3,
      'total_amount': 450,
      'campaign_balance': 0,
    },
  ];

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({
    String? campaignId,
  }) async => (entries: <Map<String, dynamic>>[], balance: 0);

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
  Future<void> createCampaign({
    required String restaurantId,
    required String? categoryId,
    required int days,
  }) async {}

  @override
  Future<void> fund({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  }) async {}

  @override
  Future<void> refund({
    required String campaignId,
    required num amount,
    required String ref,
    required String reason,
  }) async {}
}

void main() {
  Future<void> pump(WidgetTester t) async {
    await t.pumpWidget(
      MaterialApp(locale: const Locale('ar'), home: Scaffold(body: AdsPage(repo: _FakeRepo()))),
    );
    await t.pumpAndSettle();
  }

  Finder searchField() => find.descendant(of: find.byType(SearchBox), matching: find.byType(TextField));

  testWidgets('بحث الحملات: اسم جزئى، رقم متجر، جزء تليفون، ورسالة لما مفيش نتيجة', (t) async {
    await pump(t);
    expect(find.text('برجر هاوس'), findsOneWidget);
    expect(find.text('كشري التحرير'), findsOneWidget);

    // جزء من الاسم
    await t.enterText(searchField(), 'كشري');
    await t.pumpAndSettle();
    expect(find.text('كشري التحرير'), findsOneWidget);
    expect(find.text('برجر هاوس'), findsNothing);

    // رقم المتجر
    await t.enterText(searchField(), '7');
    await t.pumpAndSettle();
    expect(find.text('برجر هاوس'), findsOneWidget);
    expect(find.text('كشري التحرير'), findsNothing);

    // جزء من تليفون صاحب المتجر
    await t.enterText(searchField(), '9876');
    await t.pumpAndSettle();
    expect(find.text('كشري التحرير'), findsOneWidget);
    expect(find.text('برجر هاوس'), findsNothing);

    // مفيش نتيجة: رسالة مش قايمة فاضية
    await t.enterText(searchField(), 'زززز');
    await t.pumpAndSettle();
    expect(find.text(kAdsCampaignNoMatch), findsOneWidget);
    expect(find.text('برجر هاوس'), findsNothing);
    expect(find.text('كشري التحرير'), findsNothing);

    // وبعد مسح البحث القايمة رجعت
    await t.enterText(searchField(), '');
    await t.pumpAndSettle();
    expect(find.text('برجر هاوس'), findsOneWidget);
    expect(find.text('كشري التحرير'), findsOneWidget);
  });
}
