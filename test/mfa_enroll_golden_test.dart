import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/features/auth/domain/mfa_repo.dart';
import 'package:sahaba_admin/features/auth/presentation/mfa_enroll_page.dart';
import 'test_fonts.dart';

class _FakeMfaRepo implements MfaRepo {
  @override
  Future<({String id, String? name})?> verifiedFactor() async => null;
  @override
  Future<({String id, String secret, String uri})> enrollTotp() async => (
        id: 'factor-1',
        secret: 'JBSWY3DPEHPK3PXP',
        uri: 'otpauth://totp/Sahaba:admin?secret=JBSWY3DPEHPK3PXP&issuer=Sahaba'
      );
  @override
  Future<void> unenrollFactor(String factorId) async {}
  @override
  Future<void> mfaVerify(String factorId, String code) async {}
}

void main() {
  testWidgets('صفحة تفعيل التحقق بخطوتين — الشكل ثابت', (tester) async {
    await loadTestFonts();
    await tester.binding.setSurfaceSize(const Size(700, 1300));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(fontFamily: 'Cairo'),
      home: MfaEnrollPage(repo: _FakeMfaRepo()),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/mfa_enroll.png'));
  });
}
