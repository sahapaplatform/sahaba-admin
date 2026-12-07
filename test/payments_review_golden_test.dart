import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/payments/presentation/payments_page.dart';

import 'payments_fakes.dart';
import 'test_fonts.dart';

void main() {
  testWidgets('سجل المدفوعات — تحتاج مراجعة واسترداد', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(900, 760));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: Scaffold(body: PaymentsPage(repo: FakePaymentsRepo())),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/payments_review.png'));
    await tester.pumpWidget(const SizedBox());
  });
}
