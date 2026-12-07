import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/mfa_repo.dart';

/// حالة شاشة كود التحقق: مشغولة؟ وفيه رسالة خطأ؟
class MfaCodeState extends Equatable {
  const MfaCodeState({this.busy = false, this.err});

  final bool busy;
  final String? err;

  MfaCodeState copyWith({bool? busy, String? err, bool clearErr = false}) =>
      MfaCodeState(busy: busy ?? this.busy, err: clearErr ? null : (err ?? this.err));

  @override
  List<Object?> get props => [busy, err];
}

/// منطق كود التحقق بخطوتين: بيبعت الكود للسيرفر ويرقّى الجلسة لـaal2.
/// الشاشة بترسم MfaCodeState بس.
class MfaCodeCubit extends Cubit<MfaCodeState> {
  final String factorId;
  final MfaRepo _repo;

  MfaCodeCubit(this.factorId, {MfaRepo? repo})
      : _repo = repo ?? const ApiMfaRepo(),
        super(const MfaCodeState());

  /// (نجح؟، نفضّى خانة الكود؟) — التفريغ بيحصل لما السيرفر يرفض الكود.
  Future<(bool, bool)> submit(String code) async {
    final c = code.trim();
    if (c.length < 6) {
      emit(state.copyWith(err: kEnterSixDigits));
      return (false, false);
    }
    emit(state.copyWith(busy: true, clearErr: true));
    try {
      await _repo.mfaVerify(factorId, c);
      return (true, false);
    } catch (e) {
      emit(state.copyWith(err: errText(e)));
      return (false, true);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }
}
