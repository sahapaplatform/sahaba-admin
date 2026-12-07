import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/zones/presentation/zones_page.dart';
import 'zones_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('شاشة مناطق التشغيل — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: ZonesPage(repo: FakeZonesRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/zones_page.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
