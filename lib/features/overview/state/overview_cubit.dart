import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/overview_repo.dart';

/// حالة شاشة «نظرة عامة»: البيانات المجمّعة (Future للـLoader).
class OverviewState extends Equatable {
  const OverviewState({this.data});

  final Future<Map<String, List<Map<String, dynamic>>>>? data;

  @override
  List<Object?> get props => [data];
}

/// منطق الشاشة: تحميل المتاجر والطلبات والاشتراكات والعدّادات مرة واحدة.
class OverviewCubit extends Cubit<OverviewState> {
  final OverviewRepo _repo;

  OverviewCubit({OverviewRepo? repo})
    : _repo = repo ?? const ApiOverviewRepo(),
      super(const OverviewState()) {
    load();
  }

  void load() => emit(OverviewState(data: _build()));

  Future<Map<String, List<Map<String, dynamic>>>> _build() async {
    final r = await Future.wait([
      _repo.restaurants(),
      _repo.latestOrders(),
      _repo.subscriptions(),
      _repo.counts(),
    ]);
    return <String, List<Map<String, dynamic>>>{
      'restaurants': r[0] as List<Map<String, dynamic>>,
      'orders': r[1] as List<Map<String, dynamic>>,
      'subs': r[2] as List<Map<String, dynamic>>,
      'counts': [r[3] as Map<String, dynamic>],
    };
  }

  /// تحديث حقيقى: يمسح الكاش، يحمّل، ويستنى الداتا الجديدة (للـpull-to-refresh).
  Future<void> reload() async {
    _repo.clearCache();
    load();
    try {
      await state.data;
    } catch (_) {}
  }
}
