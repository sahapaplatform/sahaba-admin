import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import 'app_repo.dart';

/// حالة جذر التطبيق: داخل ولا لأ، شاشة استعادة كلمة السر، رسالة فوق شاشة الدخول،
/// ومفتاح الشل (بيتغيّر لما الشل لازم يتبنى من جديد بداتا جديدة).
class AppState extends Equatable {
  const AppState({
    required this.signedIn,
    required this.shellKey,
    this.recovery,
    this.notice,
  });

  final bool signedIn;
  final Key shellKey;
  final Map<String, String>? recovery;
  final String? notice;

  @override
  List<Object?> get props => [signedIn, shellKey, recovery, notice];
}

/// منطق الجذر: الجلسة، بوابة الـ2FA، وشاشة استعادة كلمة السر.
class AppCubit extends Cubit<AppState> {
  final AppRepo _repo;

  /// بوابة واحدة للتحقق بخطوتين: بتتفتح مرة واحدة مهما كترت النداءات اللى
  /// ردّت MFA_REQUIRED.
  bool mfaGateOpen = false;

  AppCubit({Map<String, String>? recovery, String? linkNotice, AppRepo? repo})
    : this._(repo ?? const ApiAppRepo(), recovery, linkNotice);

  AppCubit._(this._repo, Map<String, String>? recovery, String? linkNotice)
    : super(
        AppState(
          signedIn: _repo.signedIn && recovery == null,
          shellKey: UniqueKey(),
          recovery: recovery,
          notice: linkNotice,
        ),
      );

  /// الجلسة خلصت (401 من أى نداء): نرجع لشاشة الدخول برسالة.
  void sessionExpired() => emit(
    AppState(
      signedIn: false,
      shellKey: state.shellKey,
      notice: kSessionExpired,
    ),
  );

  void loginDone() => emit(AppState(signedIn: true, shellKey: state.shellKey));

  void recoveryDone() =>
      emit(AppState(signedIn: true, shellKey: state.shellKey));

  void recoveryCancel() =>
      emit(AppState(signedIn: state.signedIn, shellKey: state.shellKey));

  void setNotice(String message) => emit(
    AppState(
      signedIn: state.signedIn,
      shellKey: state.shellKey,
      recovery: state.recovery,
      notice: message,
    ),
  );

  /// بعد نجاح التحقق: الشل بيتعاد بناؤه بداتا جديدة.
  void resetShell() => emit(
    AppState(
      signedIn: state.signedIn,
      shellKey: UniqueKey(),
      recovery: state.recovery,
      notice: state.notice,
    ),
  );

  Future<String?> pendingMfaFactor() => _repo.pendingMfaFactor();

  Future<void> verifyAdmin() => _repo.verifyAdmin();

  Future<void> logout() async {
    await _repo.logout();
    if (!isClosed) {
      emit(AppState(signedIn: false, shellKey: state.shellKey));
    }
  }
}
