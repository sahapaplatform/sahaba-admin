import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/password_reset_repo.dart';

/// حالة شاشة كلمة السر الجديدة: مشغولة؟ رسالة الخطأ؟ اللينك بايظ؟
/// ومحتاجين كود تحقق بخطوتين قبل ما نحفظ؟
class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.busy = false,
    this.err,
    this.linkDead = false,
    this.needsCode = false,
  });

  final bool busy;
  final String? err;
  final bool linkDead;

  /// الحساب عليه تحقق بخطوتين: السيرفر رفض الحفظ من جلسة aal1، فبنعرض خطوة
  /// الكود بدل ما نقول «اللينك منتهى».
  final bool needsCode;

  ResetPasswordState copyWith({
    bool? busy,
    String? err,
    bool? linkDead,
    bool? needsCode,
    bool clearErr = false,
  }) =>
      ResetPasswordState(
        busy: busy ?? this.busy,
        err: clearErr ? null : (err ?? this.err),
        linkDead: linkDead ?? this.linkDead,
        needsCode: needsCode ?? this.needsCode,
      );

  @override
  List<Object?> get props => [busy, err, linkDead, needsCode];
}

/// منطق كلمة السر الجديدة من لينك الاستعادة: تحقق الشكل، الحفظ، والجلسة الجديدة.
/// الشاشة بترسم ResetPasswordState بس.
class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  final String accessToken;
  final PasswordResetRepo _repo;

  /// كلمة السر المستنية كود التحقق — فى الذاكرة بس، وعمرها ما بتتحط فى الحالة
  /// ولا بتتكتب فى أى حتة.
  String? _pending;

  ResetPasswordCubit({required this.accessToken, PasswordResetRepo? repo})
      : _repo = repo ?? const ApiPasswordResetRepo(),
        super(const ResetPasswordState());

  /// بيرجع true لو اتحفظت وكملنا. غير كده الحالة فيها رسالة الخطأ، أو
  /// needsCode لما السيرفر يطلب كود التحقق بخطوتين.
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
      // 401 insufficient_aal مش لينك منتهى: الحساب محتاج كود التحقق الأول.
      if (e is ApiException && e.code == 'MFA_NEEDED') {
        _pending = p1;
        emit(state.copyWith(needsCode: true, linkDead: false, clearErr: true));
        return false;
      }
      emit(state.copyWith(
        err: errText(e),
        linkDead: e is ApiException && e.code == 'RESET_LINK_EXPIRED',
      ));
      return false;
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  /// كود التحقق بخطوتين: بيرفع الجلسة ويكمّل حفظ نفس كلمة السر.
  Future<bool> submitCode(String code) async {
    final c = code.trim();
    if (c.length < 6) {
      emit(state.copyWith(err: kEnterSixDigits));
      return false;
    }
    final pw = _pending;
    if (pw == null) {
      // مفيش كلمة سر مستنية (حالة مش المفروض تحصل): نرجّع الشاشة للحفظ.
      emit(state.copyWith(err: kUnexpectedError, needsCode: false, clearErr: false));
      return false;
    }
    emit(state.copyWith(busy: true, clearErr: true));
    try {
      await _repo.complete(accessToken: accessToken, newPassword: pw, mfaCode: c);
      return true;
    } catch (e) {
      emit(state.copyWith(err: errText(e)));
      return false;
    } finally {
      emit(state.copyWith(busy: false));
    }
  }
}
