import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/core.dart';

const Object _unset = Object();

/// حالة حوار "نسيت كلمة السر": الإرسال، الخطأ، وحالة العدّاد.
class ForgotPasswordState extends Equatable {
  final bool busy;
  final bool sent;
  final String? err;
  final String sentTo;
  final int left;

  const ForgotPasswordState({
    this.busy = false,
    this.sent = false,
    this.err,
    this.sentTo = '',
    this.left = 0,
  });

  ForgotPasswordState copyWith({
    bool? busy,
    bool? sent,
    Object? err = _unset,
    String? sentTo,
    int? left,
  }) =>
      ForgotPasswordState(
        busy: busy ?? this.busy,
        sent: sent ?? this.sent,
        err: identical(err, _unset) ? this.err : err as String?,
        sentTo: sentTo ?? this.sentTo,
        left: left ?? this.left,
      );

  @override
  List<Object?> get props => [busy, sent, err, sentTo, left];
}

/// منطق إرسال لينك الاستعادة. Supabase بيسقط الطلبات المكررة لنفس الإيميل،
/// فبنمسك الزرار دقيقة كاملة بدل ما المستخدم يبعت فى الفراغ.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  Timer? _t;

  ForgotPasswordCubit() : super(const ForgotPasswordState());

  /// مفتاح رسالة لو الإيميل مش صالح، أو null.
  String? validate(String mail) =>
      (!mail.contains('@') || !mail.contains('.')) ? kEnterValidEmail : null;

  Future<void> send(String mail) async {
    if (state.left > 0) return;
    final problem = validate(mail);
    if (problem != null) {
      emit(state.copyWith(err: problem));
      return;
    }
    emit(state.copyWith(busy: true, err: null));
    try {
      await Api.i.requestPasswordReset(mail);
      emit(state.copyWith(sent: true, sentTo: mail, busy: false));
      _startCooldown();
    } catch (e) {
      emit(state.copyWith(err: errText(e), busy: false));
    }
  }

  void _startCooldown() {
    _t?.cancel();
    emit(state.copyWith(left: 60));
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      final next = state.left > 0 ? state.left - 1 : 0;
      emit(state.copyWith(left: next));
      if (next == 0) t.cancel();
    });
  }

  @override
  Future<void> close() {
    _t?.cancel();
    return super.close();
  }
}
