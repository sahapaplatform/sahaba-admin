import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'old_payments_page.dart';
import 'payments_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('سجل المدفوعات قبل إضافة المراجعة والاسترداد — للمقارنة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 760));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: OldPaymentsPage(repo: FakePaymentsRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/before_payments_review.png'));
  });
}
