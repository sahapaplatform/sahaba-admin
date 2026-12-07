import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/billing_statement_repo.dart';

/// حالة كشف الحساب: الداتا (Future للـFutureBuilder).
class BillingStatementState extends Equatable {
  const BillingStatementState({this.data});

  final Future<Map<String, dynamic>>? data;

  @override
  List<Object?> get props => [data];
}

/// منطق كشف الحساب: التحميل، وتسجيل دفعة/تسوية. الكتابة بترجّع (رسالة، isError)
/// والحوار بيعرض الـtoast، ولو نجحت بيتحمّل تانى.
class BillingStatementCubit extends Cubit<BillingStatementState> {
  final BillingStatementRepo _repo;
  final String restaurantId;

  BillingStatementCubit({
    required this.restaurantId,
    BillingStatementRepo? repo,
  }) : _repo = repo ?? const ApiBillingStatementRepo(),
       super(const BillingStatementState()) {
    load();
  }

  void load() {
    _repo.clearCache();
    emit(BillingStatementState(data: _repo.statement(restaurantId)));
  }

  /// سداد صف تسوية موجود. بترمى لو الـAPI رفضت، عشان الحوار يعرض الخطأ على الحقل.
  Future<void> settle({
    required String entryId,
    required String method,
    required String reference,
    String? paidAt,
  }) async {
    await _repo.settle(
      entryId: entryId,
      method: method,
      reference: reference,
      paidAt: paidAt,
    );
    if (!isClosed) load();
  }

  Future<(String, bool)> record({
    required bool settle,
    required num amount,
    required String note,
  }) async {
    try {
      await _repo.record(
        settle: settle,
        restaurantId: restaurantId,
        amount: amount,
        note: note,
      );
      if (!isClosed) load();
      return (kRecorded, false);
    } catch (e) {
      return (errText(e), true);
    }
  }
}
