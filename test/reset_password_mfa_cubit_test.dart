import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/features/auth/domain/password_reset_repo.dart';
import 'package:sahaba_admin/features/auth/state/reset_password_cubit.dart';

/// سلوك شاشة كلمة السر الجديدة لما الحساب عليه تحقق بخطوتين.
class _FakeRepo implements PasswordResetRepo {
  _FakeRepo(this.onComplete);
  final Future<void> Function(String newPassword, String? mfaCode) onComplete;
  final calls = <({String newPassword, String? mfaCode})>[];

  @override
  Future<void> complete({
    required String accessToken,
    required String newPassword,
    String? mfaCode,
  }) {
    calls.add((newPassword: newPassword, mfaCode: mfaCode));
    return onComplete(newPassword, mfaCode);
  }
}

/// حساب عليه TOTP: أول نداء بيرد insufficient_aal، والتانى بالكود بيكمّل.
_FakeRepo _mfaRepo() => _FakeRepo((pw, code) async {
      if (code == null) throw ApiException('MFA_NEEDED', 401);
      if (code != '123456') throw ApiException('MFA_CODE_WRONG', 422);
    });

void main() {
  group('شاشة كلمة السر الجديدة', () {
    test('لينك سليم من غير تحقق بخطوتين ⇒ اتحفظت على طول', () async {
      final repo = _FakeRepo((pw, code) async {});
      final c = ResetPasswordCubit(accessToken: 't', repo: repo);
      expect(await c.save('StrongPass123!', 'StrongPass123!'), isTrue);
      expect(c.state.needsCode, isFalse);
      expect(c.state.err, isNull);
      expect(repo.calls.single.mfaCode, isNull);
    });

    test('كلمة سر قصيرة أو مش متطابقة ⇒ رسالة والـrepo مايتنادىش', () async {
      final repo = _FakeRepo((pw, code) async {});
      final c = ResetPasswordCubit(accessToken: 't', repo: repo);
      expect(await c.save('short', 'short'), isFalse);
      expect(c.state.err, kPasswordMin12);
      expect(await c.save('StrongPass123!', 'StrongPass124!'), isFalse);
      expect(c.state.err, kPasswordMismatch);
      expect(repo.calls, isEmpty);
    });

    test('الحساب عليه تحقق بخطوتين ⇒ needsCode، وبعد الكود اتحفظت', () async {
      final repo = _mfaRepo();
      final c = ResetPasswordCubit(accessToken: 't', repo: repo);
      expect(await c.save('StrongPass123!', 'StrongPass123!'), isFalse);
      expect(c.state.needsCode, isTrue, reason: 'مش «اللينك منتهى»');
      expect(c.state.linkDead, isFalse);
      expect(c.state.err, isNull);
      expect(c.state.busy, isFalse);

      expect(await c.submitCode('123456'), isTrue);
      expect(repo.calls.length, 2);
      expect(repo.calls.last.mfaCode, '123456');
      expect(repo.calls.last.newPassword, 'StrongPass123!',
          reason: 'نفس كلمة السر اللى كتبها الأدمن تتكتب بعد التحقق');
    });

    test('كود ناقص ⇒ رسالة ومن غير نداء', () async {
      final repo = _mfaRepo();
      final c = ResetPasswordCubit(accessToken: 't', repo: repo);
      await c.save('StrongPass123!', 'StrongPass123!');
      expect(await c.submitCode('123'), isFalse);
      expect(c.state.err, kEnterSixDigits);
      expect(repo.calls.length, 1);
    });

    test('كود غلط ⇒ رسالة الكود وبنفضل على خطوة التحقق', () async {
      final repo = _mfaRepo();
      final c = ResetPasswordCubit(accessToken: 't', repo: repo);
      await c.save('StrongPass123!', 'StrongPass123!');
      expect(await c.submitCode('000000'), isFalse);
      expect(c.state.err, contains('الكود غلط'));
      expect(c.state.needsCode, isTrue);
    });

    test('لينك منتهى ⇒ linkDead برسالة اللينك', () async {
      final repo = _FakeRepo((pw, code) async => throw ApiException('RESET_LINK_EXPIRED', 401));
      final c = ResetPasswordCubit(accessToken: 't', repo: repo);
      expect(await c.save('StrongPass123!', 'StrongPass123!'), isFalse);
      expect(c.state.linkDead, isTrue);
      expect(c.state.needsCode, isFalse);
      expect(c.state.err, contains('منتهي'));
    });

    test('مشكلة شبكة ⇒ رسالة اتصال ومش لينك منتهى', () async {
      final repo = _FakeRepo((pw, code) async => throw ApiException('network', 0));
      final c = ResetPasswordCubit(accessToken: 't', repo: repo);
      expect(await c.save('StrongPass123!', 'StrongPass123!'), isFalse);
      expect(c.state.linkDead, isFalse);
      expect(c.state.needsCode, isFalse);
      expect(c.state.err, 'مفيش اتصال بالسيرفر');
    });
  });
}
