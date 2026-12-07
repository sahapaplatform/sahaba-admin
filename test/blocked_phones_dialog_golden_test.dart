import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/orders/presentation/blocked_phones_dialog.dart';
import 'orders_dialogs_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('blocked_phones_dialog — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(700, 500));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: BlockedPhonesDialog(restaurants: kRestaurantsSample, repo: FakeBlockedPhonesRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/blocked_phones_dialog.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
