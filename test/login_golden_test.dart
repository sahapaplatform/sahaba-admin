import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/auth/domain/login_repo.dart';
import 'package:sahaba_admin/features/auth/presentation/login_page.dart';

class _FakeRepo implements LoginRepo {
  @override
  Future<void> login(String mail, String pw) async {}
  @override
  Future<String?> pendingMfaFactor() async => null;
  @override
  Future<void> verifyAdmin() async {}
  @override
  Future<void> logout() async {}
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Cairo');
  for (final f in ['Cairo-Regular.ttf', 'Cairo-SemiBold.ttf', 'Cairo-Bold.ttf']) {
    loader.addFont(rootBundle.load('assets/fonts/$f'));
  }
  await loader.load();
}

void main() {
  testWidgets('شاشة الدخول — الشكل ثابت', (tester) async {
    await _loadFonts();
    await tester.binding.setSurfaceSize(const Size(600, 700));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: LoginPage(onDone: () {}, repo: _FakeRepo()),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/login.png'));
  });
}
