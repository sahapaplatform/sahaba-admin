import '../../../core/network/api.dart';

/// الواجهة اللى شاشة الدخول بتتكلم بيها مع المصادقة.
abstract class LoginRepo {
  Future<void> login(String mail, String pw);
  Future<String?> pendingMfaFactor();
  Future<void> verifyAdmin();
  Future<void> logout();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiLoginRepo implements LoginRepo {
  const ApiLoginRepo();

  @override
  Future<void> login(String mail, String pw) => Api.i.login(mail, pw);

  @override
  Future<String?> pendingMfaFactor() => Api.i.pendingMfaFactor();

  @override
  Future<void> verifyAdmin() => Api.i.verifyAdmin();

  @override
  Future<void> logout() => Api.i.logout();
}
