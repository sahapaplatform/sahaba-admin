import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/overview/domain/overview_repo.dart';
import 'package:sahaba_admin/features/overview/presentation/overview_page.dart';
import 'old_overview_page.dart' show kOvRestaurants, kOvOrders, kOvSubs, kOvCounts;
import 'test_fonts.dart';

class FakeOverviewRepo implements OverviewRepo {
  int cleared = 0;
  @override
  Future<List<Map<String, dynamic>>> restaurants() async => kOvRestaurants;
  @override
  Future<List<Map<String, dynamic>>> latestOrders() async => kOvOrders;
  @override
  Future<List<Map<String, dynamic>>> subscriptions() async => kOvSubs;
  @override
  Future<Map<String, dynamic>> counts() async => kOvCounts;
  @override
  void clearCache() => cleared++;
}

void main() {
  testWidgets('نظرة عامة — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 800));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OverviewPage(goTo: (_) {}, repo: FakeOverviewRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/overview_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
