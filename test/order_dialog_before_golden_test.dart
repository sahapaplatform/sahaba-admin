import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'old_order_dialog.dart';
import 'orders_dialogs_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('order_dialog قبل الـrefactor — للمقارنة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OldOrderDialog(kOrderSample, courierBoxRepo: FakeCourierBoxRepo(), blockPhoneRepo: FakeBlockPhoneRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_order_dialog.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
