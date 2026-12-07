import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'old_overview_page.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('نظرة عامة قبل الـrefactor — للمقارنة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 800));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OldOverviewPage(goTo: (_) {})),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_overview_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
