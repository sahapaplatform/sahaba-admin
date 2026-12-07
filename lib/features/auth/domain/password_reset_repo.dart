import '../../../core/network/api.dart';

/// الواجهة اللى شاشة كلمة السر الجديدة بتتكلم بيها مع المصادقة.
abstract class PasswordResetRepo {
  Future<void> complete({required String accessToken, required String newPassword});
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiPasswordResetRepo implements PasswordResetRepo {
  const ApiPasswordResetRepo();

  @override
  Future<void> complete({required String accessToken, required String newPassword}) =>
      Api.i.completePasswordReset(accessToken: accessToken, newPassword: newPassword);
}
