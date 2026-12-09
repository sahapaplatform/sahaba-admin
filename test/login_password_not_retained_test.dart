import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/auth/domain/login_repo.dart';
import 'package:sahaba_admin/features/auth/presentation/login_page.dart';

/// كلمة السر لازم تخرج من الشجرة فورًا — حتى لما الدخول يفشل.
/// قبل الإصلاح كانت بتفضل في الحقل بعد الفشل، وFlutter كان بيوريها نص صريح
/// لأي حد بيقرا شجرة الـaccessibility بتاعة الصفحة.
class _FailingRepo implements LoginRepo {
  int calls = 0;
  @override
  Future<void> login(String mail, String pw) async {
    calls++;
    throw ApiException('invalid_credentials', 400);
  }

  @override
  Future<String?> pendingMfaFactor() async => null;
  @override
  Future<void> verifyAdmin() async {}
  @override
  Future<void> logout() async {}
}

void main() {
  testWidgets('كلمة السر مبتفضلش في الحقل بعد محاولة دخول فاشلة', (tester) async {
    final repo = _FailingRepo();
    await tester.pumpWidget(MaterialApp(home: LoginPage(onDone: () {}, repo: repo)));
    await tester.pump();

    const secret = 'Sup3r-Secret-Pass!';
    await tester.enterText(find.byType(TextField).at(0), 'admin@example.com');
    await tester.enterText(find.byType(TextField).at(1), secret);
    await tester.pump();

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(repo.calls, 1, reason: 'المحاولة وصلت للسيرفر');

    // ١) الحقل نفسه فاضي — مفيش قيمة محفوظة في الشجرة.
    final pwField = tester.widget<EditableText>(find.byType(EditableText).at(1));
    expect(pwField.controller.text, isEmpty);
    expect(find.text(secret), findsNothing);
  });
}
