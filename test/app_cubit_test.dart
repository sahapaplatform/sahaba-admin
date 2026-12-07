import 'package:flutter_test/flutter_test.dart';
import 'package:sahaba_admin/app/app_cubit.dart';
import 'package:sahaba_admin/app/app_repo.dart';
import 'package:sahaba_admin/core/core.dart';

class _FakeRepo implements AppRepo {
  _FakeRepo({this.signedInNow = false, this.factor});
  bool signedInNow;
  String? factor;
  int logouts = 0;
  int verifies = 0;

  @override
  bool get signedIn => signedInNow;
  @override
  Future<String?> pendingMfaFactor() async => factor;
  @override
  Future<void> verifyAdmin() async => verifies++;
  @override
  Future<void> logout() async {
    logouts++;
    signedInNow = false;
  }
}

void main() {
  test('البداية: داخل لو فيه جلسة، ورسالة اللينك بتظهر', () {
    final c = AppCubit(repo: _FakeRepo(signedInNow: true), linkNotice: 'لينك قديم');
    expect(c.state.signedIn, true);
    expect(c.state.notice, 'لينك قديم');
    c.close();
  });

  test('لينك الاستعادة بيغلب الجلسة المحفوظة', () {
    final c = AppCubit(repo: _FakeRepo(signedInNow: true), recovery: {'access_token': 't'});
    expect(c.state.signedIn, false);
    expect(c.state.recovery, isNotNull);
    c.recoveryDone();
    expect(c.state.signedIn, true);
    expect(c.state.recovery, isNull);
    c.close();
  });

  test('الجلسة اللى خلصت بترجّع لشاشة الدخول برسالة', () {
    final c = AppCubit(repo: _FakeRepo(signedInNow: true));
    c.sessionExpired();
    expect(c.state.signedIn, false);
    expect(c.state.notice, kSessionExpired);
    expect(c.state.recovery, isNull);
    c.close();
  });

  test('resetShell بيدّى مفتاح جديد للشل', () {
    final c = AppCubit(repo: _FakeRepo());
    final first = c.state.shellKey;
    c.resetShell();
    expect(identical(c.state.shellKey, first), false);
    c.close();
  });

  test('logout بينادى الريبو وبيرجّع لشاشة الدخول', () async {
    final repo = _FakeRepo(signedInNow: true);
    final c = AppCubit(repo: repo);
    await c.logout();
    expect(repo.logouts, 1);
    expect(c.state.signedIn, false);
    c.close();
  });

  test('pendingMfaFactor وverifyAdmin بيعدّوا على الريبو', () async {
    final repo = _FakeRepo(factor: 'f1');
    final c = AppCubit(repo: repo);
    expect(await c.pendingMfaFactor(), 'f1');
    await c.verifyAdmin();
    expect(repo.verifies, 1);
    c.close();
  });
}
