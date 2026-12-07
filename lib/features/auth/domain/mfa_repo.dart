import '../../../core/network/api.dart';

/// الواجهة اللى صفحة تفعيل التحقق بخطوتين بتتكلم بيها مع مصادقة Supabase.
abstract class MfaRepo {
  Future<({String id, String? name})?> verifiedFactor();
  Future<({String id, String secret, String uri})> enrollTotp();
  Future<void> unenrollFactor(String factorId);
  Future<void> mfaVerify(String factorId, String code);
}

/// التنفيذ الحقيقى فوق Api.i.
class ApiMfaRepo implements MfaRepo {
  const ApiMfaRepo();

  @override
  Future<({String id, String? name})?> verifiedFactor() => Api.i.verifiedFactor();

  @override
  Future<({String id, String secret, String uri})> enrollTotp() => Api.i.enrollTotp();

  @override
  Future<void> unenrollFactor(String factorId) => Api.i.unenrollFactor(factorId);

  @override
  Future<void> mfaVerify(String factorId, String code) => Api.i.mfaVerify(factorId, code);
}
