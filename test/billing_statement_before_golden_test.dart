import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'old_billing_statement.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('كشف حساب المتجر قبل الـrefactor — للمقارنة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OldBillingStatement(const {'restaurant_id': 'r1', 'name': 'مطعم النخيل'})),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_billing_statement.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
