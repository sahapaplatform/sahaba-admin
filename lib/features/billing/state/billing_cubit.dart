import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/billing_repo.dart';

/// حالة التقارير المالية: الشهر المعروض، الفلتر، وداتا الشهر.
class BillingState extends Equatable {
  const BillingState({required this.future, required this.month, this.filter = 'all'});

  final Future<Map<String, dynamic>> future;
  final DateTime month;

  /// all | due_to_us | due_to_them | partners
  final String filter;

  bool get isCurrentMonth {
    final n = DateTime.now();
    return month.year == n.year && month.month == n.month;
  }

  BillingState copyWith({Future<Map<String, dynamic>>? future, DateTime? month, String? filter}) =>
      BillingState(
        future: future ?? this.future,
        month: month ?? this.month,
        filter: filter ?? this.filter,
      );

  @override
  List<Object?> get props => [future, month, filter];
}

/// منطق التقارير المالية: تحميل شهر، التنقل بين الشهور، والفلترة.
/// الويدجت بيرسم BillingState بس.
class BillingCubit extends Cubit<BillingState> {
  BillingCubit({BillingRepo? repo})
      : _repo = repo ?? const ApiBillingRepo(),
        super(BillingState(future: Future<Map<String, dynamic>>.value(const {}), month: _thisMonth())) {
    reload();
  }

  final BillingRepo _repo;

  static DateTime _thisMonth() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, 1);
  }

  void reload() => emit(state.copyWith(future: _repo.month(state.month)));

  /// [d] = -1 للشهر اللى فات، +1 للشهر اللى جاى.
  void shift(int d) {
    final m = DateTime(state.month.year, state.month.month + d, 1);
    emit(state.copyWith(month: m, future: _repo.month(m)));
  }

  void setFilter(String f) => emit(state.copyWith(filter: f));
}
