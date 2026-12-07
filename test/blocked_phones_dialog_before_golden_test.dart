import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'old_blocked_phones_dialog.dart';
import 'orders_dialogs_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('blocked_phones_dialog قبل الـrefactor — للمقارنة', (tester) async {
    await loadTestFonts();
    oldLoadBlocked = ({restaurantId}) async => kBlockedSample.map((e) => {...e}).toList();
    await tester.binding.setSurfaceSize(const Size(700, 500));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OldBlockedPhonesDialog(restaurants: kRestaurantsSample)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_blocked_phones_dialog.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
