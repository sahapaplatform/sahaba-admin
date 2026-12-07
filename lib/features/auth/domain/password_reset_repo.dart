import '../../../core/network/api.dart';

/// الواجهة اللى شاشة كلمة السر الجديدة بتتكلم بيها مع المصادقة.
abstract class PasswordResetRepo {
  /// [mfaCode] بيتنادى بس لما الحساب عليه تحقق بخطوتين: بنرفع جلسة الاستعادة
  /// لـaal2 بالكود وبعدين نحفظ كلمة السر.
  Future<void> complete({
    required String accessToken,
    required String newPassword,
    String? mfaCode,
  });
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiPasswordResetRepo implements PasswordResetRepo {
  const ApiPasswordResetRepo();

  @override
  Future<void> complete({
    required String accessToken,
    required String newPassword,
    String? mfaCode,
  }) =>
      Api.i.completePasswordReset(
          accessToken: accessToken, newPassword: newPassword, mfaCode: mfaCode);
}
