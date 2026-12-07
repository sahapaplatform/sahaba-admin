import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/plans_repo.dart';

/// حالة شاشة الباقات: القايمة (Future للـLoader).
class PlansState extends Equatable {
  const PlansState({this.plans});

  final Future<List<Map<String, dynamic>>>? plans;

  @override
  List<Object?> get props => [plans];
}

/// منطق الشاشة: تحميل الباقات، والتحديث اللى بيمسح الكاش الأول.
class PlansCubit extends Cubit<PlansState> {
  final PlansRepo _repo;

  PlansCubit({PlansRepo? repo})
    : _repo = repo ?? const ApiPlansRepo(),
      super(const PlansState()) {
    load();
  }

  void load() => emit(PlansState(plans: _repo.plans()));

  /// تحديث حقيقى: يمسح الكاش، يحمّل، ويستنى الداتا الجديدة (للـpull-to-refresh).
  Future<void> reload() async {
    _repo.clearCache();
    load();
    try {
      await state.plans;
    } catch (_) {}
  }
}
