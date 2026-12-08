import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/courier_ledger_repo.dart';

class CourierLedgerState extends Equatable {
  const CourierLedgerState({required this.future, this.busy = false});

  final Future<dynamic> future;
  final bool busy;

  CourierLedgerState copyWith({Future<dynamic>? future, bool? busy}) =>
      CourierLedgerState(
        future: future ?? this.future,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [future, busy];
}

/// منطق عهدة المندوب: تحميل الصناديق والحركات، وتسجيل حركة جديدة.
/// الحركات مبتتعدلش ولا بتتمسح: التصحيح بحركة جديدة.
class CourierLedgerCubit extends Cubit<CourierLedgerState> {
  final String courierId;
  final CourierLedgerRepo _repo;

  CourierLedgerCubit(this.courierId, {CourierLedgerRepo? repo})
    : _repo = repo ?? const ApiCourierLedgerRepo(),
      super(
        CourierLedgerState(
          future: (repo ?? const ApiCourierLedgerRepo()).ledger(courierId),
        ),
      );

  void reload() => emit(state.copyWith(future: _repo.ledger(courierId)));

  /// [neg] للتصحيح بس: بيخصم من المندوب بدل ما يضيف له.
  Future<(String, bool)?> addEntry({
    required String type,
    required num amount,
    required String reason,
    required String reference,
    bool neg = false,
  }) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    try {
      await _repo.addEntry(
        courierId,
        type: type,
        amount: type == 'adjustment' && neg ? -amount : amount,
        reason: reason.trim(),
        reference: reference.trim(),
      );
      _repo.clearCache();
      reload();
      return (kLogged, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }
}
