import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'old_courier_performance_page.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('شاشة أداء المناديب قبل الـrefactor — للمقارنة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(1100, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: const Scaffold(body: OldCourierPerformancePage()),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_courier_performance_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
