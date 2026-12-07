import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/auth/domain/password_reset_repo.dart';
import 'package:sahaba_admin/features/auth/presentation/reset_password_page.dart';

class _FakeRepo implements PasswordResetRepo {
  @override
  Future<void> complete({required String accessToken, required String newPassword}) async {}
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  testWidgets('كلمة السر الجديدة — الشكل ثابت', (tester) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(600, 620));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: ResetPasswordPage(
        recovery: const {'access_token': 't'},
        onDone: () {},
        onCancel: () {},
        repo: _FakeRepo(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reset_password.png'));
  });
}
