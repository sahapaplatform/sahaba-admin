import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/blocked_phones_repo.dart';

/// حالة حوار الأرقام المحجوبة: القايمة (Future للـLoader).
class BlockedPhonesState extends Equatable {
  const BlockedPhonesState({this.rows});

  final Future<List<Map<String, dynamic>>>? rows;

  @override
  List<Object?> get props => [rows];
}

/// منطق الحوار: تحميل القايمة وفك الحجب. فك الحجب بيرجّع (رسالة، isError)
/// والحوار بيعرض الـtoast، ولو نجح القايمة بتتحمّل تانى.
class BlockedPhonesCubit extends Cubit<BlockedPhonesState> {
  final BlockedPhonesRepo _repo;
  final String? restaurantId;

  BlockedPhonesCubit({this.restaurantId, BlockedPhonesRepo? repo})
    : _repo = repo ?? const ApiBlockedPhonesRepo(),
      super(const BlockedPhonesState()) {
    load();
  }

  void load() =>
      emit(BlockedPhonesState(rows: _repo.list(restaurantId: restaurantId)));

  Future<(String, bool)> unblock(Map<String, dynamic> b) async {
    try {
      await _repo.unblock(b['id'] as String);
      if (!isClosed) load();
      return (phoneUnblockedDone, false);
    } catch (e) {
      return (errText(e), true);
    }
  }
}
