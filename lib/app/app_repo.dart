import '../core/core.dart';

/// الواجهة اللى جذر التطبيق بيتكلم بيها مع الجلسة والـMFA.
abstract class AppRepo {
  /// فيه جلسة محفوظة على الجهاز؟
  bool get signedIn;

  /// عامل الـ2FA المعلّق، أو null لو مفيش عامل مفعّل.
  Future<String?> pendingMfaFactor();

  /// بيتأكد إن الجلسة بقت أدمين بعد نجاح خطوة التحقق.
  Future<void> verifyAdmin();

  Future<void> logout();
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiAppRepo implements AppRepo {
  const ApiAppRepo();

  @override
  bool get signedIn => Api.i.signedIn;

  @override
  Future<String?> pendingMfaFactor() => Api.i.pendingMfaFactor();

  @override
  Future<void> verifyAdmin() => Api.i.verifyAdmin();

  @override
  Future<void> logout() => Api.i.logout();
}
