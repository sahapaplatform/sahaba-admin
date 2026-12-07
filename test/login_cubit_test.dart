import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/core/network/api.dart';
import 'package:sahaba_admin/features/auth/domain/login_repo.dart';
import 'package:sahaba_admin/features/auth/state/login_cubit.dart';

class _FakeRepo implements LoginRepo {
  _FakeRepo({this.factor, this.loginError, this.adminError});

  final String? factor;
  final ApiException? loginError;
  final ApiException? adminError;
  int logouts = 0;

  @override
  Future<void> login(String mail, String pw) async {
    if (loginError != null) throw loginError!;
  }

  @override
  Future<String?> pendingMfaFactor() async => factor;

  @override
  Future<void> verifyAdmin() async {
    if (adminError != null) throw adminError!;
  }

  @override
  Future<void> logout() async => logouts++;
}

void main() {
  test('حساب عليه عامل ⇒ خطوة الكود بالـfactor الصح', () async {
    final c = LoginCubit(repo: _FakeRepo(factor: 'f1'));
    final step = await c.submit('a@b.c', 'pw');
    expect(step, isA<LoginStepCode>());
    expect((step as LoginStepCode).factorId, 'f1');
    expect(c.state.busy, isFalse);
  });

  test('MFA_REQUIRED ومفيش عامل ⇒ خطوة التفعيل مش فشل دخول', () async {
    final c = LoginCubit(repo: _FakeRepo(loginError: ApiException('MFA_REQUIRED', 401)));
    final step = await c.submit('a@b.c', 'pw');
    expect(step, isA<LoginStepEnroll>());
    expect(c.state.err, isNull);
  });

  test('كلمة سر غلط ⇒ فشل ورسالة', () async {
    final c = LoginCubit(repo: _FakeRepo(loginError: ApiException('invalid_credentials', 400)));
    final step = await c.submit('a@b.c', 'pw');
    expect(step, isA<LoginStepFailed>());
    expect(c.state.err, isNotNull);
  });

  test('دخول ناجح ⇒ Done', () async {
    final c = LoginCubit(repo: _FakeRepo());
    expect(await c.submit('a@b.c', 'pw'), isA<LoginStepDone>());
  });

  test('إلغاء خطوة التحقق ⇒ قفل الجلسة ورسالة', () async {
    final repo = _FakeRepo(factor: 'f1');
    final c = LoginCubit(repo: repo);
    await c.abort('لازم كود التحقق');
    expect(repo.logouts, 1);
    expect(c.state.err, isNotNull);
  });
}
