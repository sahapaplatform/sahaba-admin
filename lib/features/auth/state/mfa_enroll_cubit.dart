import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/core.dart';
import '../domain/mfa_repo.dart';

/// حالة صفحة تفعيل التحقق بخطوتين.
class MfaEnrollState extends Equatable {
  final bool busy;
  final bool done;
  final String? err;
  final String? factorId;
  final String? secret;
  final String? uri;
  final String? onId;
  final String? onName;

  const MfaEnrollState({
    this.busy = true,
    this.done = false,
    this.err,
    this.factorId,
    this.secret,
    this.uri,
    this.onId,
    this.onName,
  });

  MfaEnrollState copyWith({
    bool? busy,
    bool? done,
    String? err,
    bool clearErr = false,
    String? factorId,
    String? secret,
    String? uri,
    String? onId,
    String? onName,
    bool clearOn = false,
  }) =>
      MfaEnrollState(
        busy: busy ?? this.busy,
        done: done ?? this.done,
        err: clearErr ? null : (err ?? this.err),
        factorId: factorId ?? this.factorId,
        secret: secret ?? this.secret,
        uri: uri ?? this.uri,
        onId: clearOn ? null : (onId ?? this.onId),
        onName: clearOn ? null : (onName ?? this.onName),
      );

  @override
  List<Object?> get props => [busy, done, err, factorId, secret, uri, onId, onName];
}

/// منطق تفعيل/تعطيل التحقق بخطوتين للادمن المسجّل.
class MfaEnrollCubit extends Cubit<MfaEnrollState> {
  final MfaRepo _repo;

  MfaEnrollCubit({MfaRepo? repo}) : _repo = repo ?? const ApiMfaRepo(), super(const MfaEnrollState());

  /// لو الحساب مفعّل بالفعل بنعرض الحالة دى بدل ما نطلب عامل تانى السيرفر هيرفضه.
  Future<void> init() async {
    try {
      final on = await _repo.verifiedFactor();
      if (on != null) {
        emit(state.copyWith(onId: on.id, onName: on.name, busy: false));
        return;
      }
    } on ApiException catch (e) {
      // فشل شبكة مش معناه «مفيش عامل»: منعرضش شاشة تفعيل جديدة على شك.
      if (e.code == 'network') {
        emit(state.copyWith(err: errText(e), busy: false));
        return;
      }
    } catch (_) {}
    await start();
  }

  Future<void> start() async {
    emit(state.copyWith(busy: true, clearErr: true));
    try {
      final r = await _repo.enrollTotp();
      emit(state.copyWith(factorId: r.id, secret: r.secret, uri: r.uri));
    } catch (e) {
      emit(state.copyWith(err: errText(e)));
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  Future<void> disable() async {
    final id = state.onId;
    if (id == null) return;
    emit(state.copyWith(busy: true, clearErr: true));
    try {
      await _repo.unenrollFactor(id);
      emit(state.copyWith(clearOn: true));
      await start();
    } catch (e) {
      emit(state.copyWith(err: errText(e)));
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  /// (نجح؟، نفضّى خانة الكود؟) — التفريغ بيحصل لما السيرفر يرفض الكود.
  Future<(bool, bool)> confirm(String code) async {
    final id = state.factorId;
    if (id == null) return (false, false);
    if (code.length < 6) {
      emit(state.copyWith(err: kEnterSixDigits));
      return (false, false);
    }
    emit(state.copyWith(busy: true, clearErr: true));
    try {
      await _repo.mfaVerify(id, code);
      emit(state.copyWith(done: true));
      return (true, false);
    } catch (e) {
      emit(state.copyWith(err: errText(e)));
      return (false, true);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  /// الرجوع من غير تأكيد بيسحب العامل النص-مفعّل، وبيرجع هل التفعيل خلص.
  Future<bool> cancel() async {
    final id = state.factorId;
    if (id != null && !state.done) {
      try {
        await _repo.unenrollFactor(id);
      } catch (_) {}
    }
    return state.done;
  }
}
