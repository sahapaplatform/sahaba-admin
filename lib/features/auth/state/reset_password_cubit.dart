import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/password_reset_repo.dart';

/// حالة شاشة كلمة السر الجديدة: مشغولة؟ رسالة الخطأ؟ واللينك بايظ؟
class ResetPasswordState extends Equatable {
  const ResetPasswordState({this.busy = false, this.err, this.linkDead = false});

  final bool busy;
  final String? err;
  final bool linkDead;

  ResetPasswordState copyWith({bool? busy, String? err, bool? linkDead, bool clearErr = false}) =>
      ResetPasswordState(
        busy: busy ?? this.busy,
        err: clearErr ? null : (err ?? this.err),
        linkDead: linkDead ?? this.linkDead,
      );

  @override
  List<Object?> get props => [busy, err, linkDead];
}

/// منطق كلمة السر الجديدة من لينك الاستعادة: تحقق الشكل، الحفظ، والجلسة الجديدة.
/// الشاشة بترسم ResetPasswordState بس.
class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  final String accessToken;
  final PasswordResetRepo _repo;

  ResetPasswordCubit({required this.accessToken, PasswordResetRepo? repo})
      : _repo = repo ?? const ApiPasswordResetRepo(),
        super(const ResetPasswordState());

  /// بيرجع true لو اتحفظت وكملنا. غير كده الحالة فيها رسالة الخطأ.
  Future<bool> save(String p1, String p2) async {
    if (p1.length < 12) {
      emit(state.copyWith(err: kPasswordMin12));
      return false;
    }
    if (p1 != p2) {
      emit(state.copyWith(err: kPasswordMismatch));
      return false;
    }
    emit(state.copyWith(busy: true, clearErr: true));
    try {
      await _repo.complete(accessToken: accessToken, newPassword: p1);
      return true;
    } catch (e) {
      emit(state.copyWith(
        err: errText(e),
        linkDead: e is ApiException && e.code == 'RESET_LINK_EXPIRED',
      ));
      return false;
    } finally {
      emit(state.copyWith(busy: false));
    }
  }
}
