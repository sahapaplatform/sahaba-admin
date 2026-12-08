import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/constants/app_strings.dart';
import 'package:sahaba_admin/features/ads/domain/ads_repo.dart';
import 'package:sahaba_admin/features/ads/presentation/ads_page.dart';
import 'test_fonts.dart';

class _Repo implements AdsRepo {
  _Repo({this.hasMore = false});

  final bool hasMore;

  @override
  Future<List<Map<String, dynamic>>> stores() async => const [];

  @override
  Future<List<Map<String, dynamic>>> categories() async => const [];

  @override
  Future<List<Map<String, dynamic>>> campaigns({String? status}) async =>
      const [];

  @override
  Future<({List<Map<String, dynamic>> entries, num? balance})> ledger({
    String? campaignId,
  }) async => (entries: const <Map<String, dynamic>>[], balance: 0);

  @override
  Future<AdsLedgerPageData> ledgerPage({
    String? campaignId,
    int limit = 500,
    String? before,
  }) async => AdsLedgerPageData(
    const [
      {'id': 'l1', 'kind': 'funding', 'amount': 120, 'ref': 'R1'},
    ],
    balance: 0,
    total: hasMore ? 2 : 1,
    hasMore: hasMore,
    nextCursor: hasMore ? '2026-12-08T10:00:00.000Z|l1' : null,
  );

  @override
  Future<Map<String, dynamic>> config() async => const {};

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

void _dumpTexts(WidgetTester tester, String tag) {
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .where((t) => t.isNotEmpty)
      .toList();
  debugPrint('DUMP[$tag] ${texts.join(" | ")}');
}

Future<void> _openLedger(WidgetTester tester, AdsRepo repo) async {
  await loadTestFonts();
  await tester.binding.setSurfaceSize(const Size(1100, 760));
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: AdsPage(repo: repo)),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byType(Tab).at(1));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  _dumpTexts(tester, 'after-tap');
  final tv = find.byType(TabBarView);
  debugPrint(
    'DUMP2 tv=${tv.evaluate().length} size=${tv.evaluate().isEmpty ? "-" : tester.getSize(tv.first)} '
    'listviews=${find.byType(ListView).evaluate().length} '
    'spinners=${find.byType(CircularProgressIndicator).evaluate().length}',
  );
}

void main() {
  testWidgets('العداد ظاهر دايمًا، وزرار «حمّل الأقدم» بيختفي لما مفيش أقدم', (
    tester,
  ) async {
    await _openLedger(tester, _Repo());
    expect(find.textContaining(kAuditShownRows), findsOneWidget);
    expect(find.text(kAuditLoadOlder), findsNothing);
  });

  testWidgets('الزرار بيظهر لما فيه قيود أقدم', (tester) async {
    await _openLedger(tester, _Repo(hasMore: true));
    expect(find.textContaining(kAuditShownRows), findsOneWidget);
    expect(find.text(kAuditLoadOlder), findsOneWidget);
  });
}
