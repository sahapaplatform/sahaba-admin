import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/login_repo.dart';

/// الخطوة اللى الشاشة تعملها بعد كلمة السر. التنقّل مسؤولية الويدجت.
sealed class LoginStep {
  const LoginStep();
}

/// خلصنا: الجلسة سليمة والحقوق اتأكدت.
class LoginStepDone extends LoginStep {
  const LoginStepDone();
}

/// الحساب عليه عامل مفعّل: محتاج كود التحقق.
class LoginStepCode extends LoginStep {
  final String factorId;
  const LoginStepCode(this.factorId);
}

/// الحساب مفيهوش عامل: محتاج تفعيل التحقق بخطوتين.
class LoginStepEnroll extends LoginStep {
  const LoginStepEnroll();
}

/// فشل: الرسالة موجودة فى الحالة.
class LoginStepFailed extends LoginStep {
  const LoginStepFailed();
}

class LoginState extends Equatable {
  const LoginState({this.busy = false, this.err});

  final bool busy;
  final String? err;

  LoginState copyWith({bool? busy, String? err, bool clearErr = false}) =>
      LoginState(busy: busy ?? this.busy, err: clearErr ? null : (err ?? this.err));

  @override
  List<Object?> get props => [busy, err];
}

/// منطق الدخول: كلمة السر، خطوة التحقق التانية، وفحص صلاحية الأدمن.
/// الويدجت بيرسم LoginState بس ويتنقّل حسب LoginStep.
class LoginCubit extends Cubit<LoginState> {
  final LoginRepo _repo;

  LoginCubit({LoginRepo? repo, String? notice})
      : _repo = repo ?? const ApiLoginRepo(),
        super(LoginState(err: notice));

  Future<LoginStep> submit(String mail, String pw) async {
    emit(state.copyWith(busy: true, clearErr: true));
    var needsMfa = false;
    try {
      try {
        await _repo.login(mail, pw);
      } on ApiException catch (e) {
        // 401 MFA_REQUIRED بعد كلمة السر مش فشل دخول: الحساب محتاج خطوة تحقق
        // تانية — كود لو فيه عامل مفعّل، أو تفعيل لو مفيهوش.
        if (e.code != 'MFA_REQUIRED') rethrow;
        needsMfa = true;
      }
      // With a verified second factor the password alone only gets an aal1
      // session, which the admin API refuses. The code is what makes it usable.
      final factor = await _repo.pendingMfaFactor();
      if (factor != null) return LoginStepCode(factor);
      if (needsMfa) return const LoginStepEnroll();
      // login() skipped the admin check for the aal1 session; with no factor
      // at all there is nothing to answer, so the rights check runs now.
      await _repo.verifyAdmin();
      return const LoginStepDone();
    } catch (e) {
      emit(state.copyWith(err: errText(e)));
      return const LoginStepFailed();
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  /// بعد ما الكود/التفعيل يخلص: الجلسة بقت aal2، فبنعيد فحص الحقوق.
  /// بيرجع رسالة الخطأ أو null لو تمام.
  Future<String?> afterSecondStep() async {
    emit(state.copyWith(busy: true, clearErr: true));
    try {
      await _repo.verifyAdmin();
      return null;
    } catch (e) {
      emit(state.copyWith(err: errText(e)));
      return errText(e);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  /// المستخدم لغى خطوة التحقق: بنقفل الجلسة الناقصة (aal1) زى الأول.
  Future<void> abort(String msg) async {
    await _repo.logout();
    emit(state.copyWith(err: msg));
  }

  void setError(String msg) => emit(state.copyWith(err: msg));
}
