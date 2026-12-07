import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/auth/domain/mfa_repo.dart';
import 'package:sahaba_admin/features/auth/presentation/mfa_code_page.dart';
import 'test_fonts.dart';

class _FakeRepo implements MfaRepo {
  @override
  Future<({String id, String? name})?> verifiedFactor() async => null;
  @override
  Future<({String id, String secret, String uri})> enrollTotp() async => (id: 'f1', secret: 'SECRET', uri: 'otpauth://x');
  @override
  Future<void> unenrollFactor(String factorId) async {}
  @override
  Future<void> mfaVerify(String factorId, String code) async {}
}

void main() {
  testWidgets('شاشة كود التحقق — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(700, 560));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: MfaCodePage(factorId: 'f1', repo: _FakeRepo()),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mfa_code.png'));
  });
}
