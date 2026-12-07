import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'old_zones_page.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('شاشة مناطق التشغيل قبل الـrefactor — للمقارنة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: const Scaffold(body: OldZonesPage()),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_zones_page.png'));
  });
}
