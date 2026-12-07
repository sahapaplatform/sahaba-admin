import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/courier_performance_repo.dart';

/// حالة شاشة «أداء المناديب»: الداتا (Future للـLoader) والفترة المختارة بالأيام.
class CourierPerformanceState extends Equatable {
  const CourierPerformanceState({this.data, this.days = 7});

  final Future<dynamic>? data;
  final int days;

  CourierPerformanceState copyWith({Future<dynamic>? data, int? days}) =>
      CourierPerformanceState(data: data ?? this.data, days: days ?? this.days);

  @override
  List<Object?> get props => [data, days];
}

/// منطق الشاشة: حساب الفترة (اليوم بتوقيت القاهرة UTC+2) وتحميل الداتا.
class CourierPerformanceCubit extends Cubit<CourierPerformanceState> {
  final CourierPerformanceRepo _repo;
  final DateTime Function() _now;

  CourierPerformanceCubit({
    CourierPerformanceRepo? repo,
    DateTime Function()? now,
  }) : _repo = repo ?? const ApiCourierPerformanceRepo(),
       _now = now ?? DateTime.now,
       super(const CourierPerformanceState()) {
    load();
  }

  static String _d(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  void load() {
    // اليوم بتوقيت القاهرة (UTC+2 ثابت في الحساب ده كفاية لتحديد اليوم)
    final today = _now().toUtc().add(const Duration(hours: 2));
    final from = today.subtract(Duration(days: state.days - 1));
    emit(
      state.copyWith(
        data: _repo.performance(from: _d(from), to: _d(today)),
      ),
    );
  }

  void setDays(int d) {
    emit(state.copyWith(days: d));
    load();
  }
}
