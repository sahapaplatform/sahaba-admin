import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/shell/presentation/nav_badge.dart';

import 'test_fonts.dart';

void main() {
  testWidgets('عدّاد القايمة الجانبية — الشكل', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(160, 80));
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Cairo'),
        home: Scaffold(
          backgroundColor: Colors.white,
          body: const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [NavBadge(count: 3), NavBadge(count: 0)],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/nav_badge.png'),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
