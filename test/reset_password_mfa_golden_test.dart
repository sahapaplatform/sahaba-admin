import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/network/api.dart';
import 'package:sahaba_admin/features/auth/domain/password_reset_repo.dart';
import 'package:sahaba_admin/features/auth/presentation/reset_password_page.dart';
import 'test_fonts.dart';

/// حساب عليه تحقق بخطوتين: السيرفر بيرفض الحفظ من جلسة aal1.
class _MfaRepo implements PasswordResetRepo {
  @override
  Future<void> complete({
    required String accessToken,
    required String newPassword,
    String? mfaCode,
  }) async {
    if (mfaCode == null) throw ApiException('MFA_NEEDED', 401);
  }
}

void main() {
  testWidgets('كلمة السر الجديدة — خطوة كود التحقق ثابتة', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(600, 620));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: ResetPasswordPage(
        recovery: const {'access_token': 't'},
        onDone: () {},
        onCancel: () {},
        repo: _MfaRepo(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField).at(0), 'StrongPass123!');
    await tester.enterText(find.byType(TextField).at(1), 'StrongPass123!');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/reset_password_mfa.png'));
  });
}
