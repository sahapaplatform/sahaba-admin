import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/refunds_repo.dart';

class RefundsState extends Equatable {
  const RefundsState({required this.future, this.busy = false});

  final Future<List<Map<String, dynamic>>> future;
  final bool busy;

  RefundsState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    bool? busy,
  }) => RefundsState(future: future ?? this.future, busy: busy ?? this.busy);

  @override
  List<Object?> get props => [future, busy];
}

/// منطق الاستردادات: تحميل القائمة وإعادة محاولة الاسترداد اللى فشل.
/// الشاشة بترسم RefundsState بس.
class RefundsCubit extends Cubit<RefundsState> {
  RefundsCubit({RefundsRepo? repo})
    : _repo = repo ?? const ApiRefundsRepo(),
      super(
        RefundsState(
          future: Future<List<Map<String, dynamic>>>.value(const []),
        ),
      ) {
    load();
  }

  final RefundsRepo _repo;

  void load() => emit(state.copyWith(future: _repo.list()));

  /// بيرجع (رسالة، هل هى خطأ؟) — الشاشة بتطلّعها toast.
  Future<(String, bool)?> retry(String id) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    try {
      await _repo.retry(id);
      _repo.clearCache();
      load();
      return (kRefundResent, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }
}
