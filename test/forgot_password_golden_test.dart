import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/auth/presentation/forgot_password_dialog.dart';
import 'test_fonts.dart';

/// حماية انحدار لحوار «نسيت كلمة السر» — نفس فكرة باقى الـgoldens.
void main() {
  testWidgets('حوار نسيت كلمة السر — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(700, 800));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: const Scaffold(body: Center(child: ForgotPasswordDialog(initial: 'owner@example.com'))),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/forgot_password.png'));
  });
}
