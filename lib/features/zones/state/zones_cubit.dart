import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/zones_repo.dart';

/// حالة شاشة مناطق التشغيل: المحافظات (ومعاها أحياؤها) + انتظار أثناء الكتابة.
class ZonesState extends Equatable {
  const ZonesState({this.future, this.busy = false});

  final Future<List<Map<String, dynamic>>>? future;
  final bool busy;

  ZonesState copyWith({Future<List<Map<String, dynamic>>>? future, bool? busy}) =>
      ZonesState(future: future ?? this.future, busy: busy ?? this.busy);

  @override
  List<Object?> get props => [future, busy];
}

/// منطق الشاشة: القايمة، مفتاح المحافظة، ومفتاح الحي.
///
/// مفيش أى نداء بيانات فى الويدجت: الشاشة بترسم ZonesState بس.
class ZonesCubit extends Cubit<ZonesState> {
  final ZonesRepo _repo;

  ZonesCubit({ZonesRepo? repo})
    : _repo = repo ?? const ApiZonesRepo(),
      super(const ZonesState()) {
    load();
  }

  ZonesRepo get repo => _repo;

  void load() {
    emit(state.copyWith(future: _repo.list(), busy: false));
  }

  void reload() {
    _repo.clearCache();
    load();
  }

  /// مفتاح المحافظة. بيرجّع (رسالة، فيه خطأ؟) بدل ما الويدجت تمسك استثناء.
  Future<(String, bool)> setGovernorateOpen(Map<String, dynamic> g, bool open) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      await _repo.setGovernorateOpen((g['governorate_id'] as num).toInt(), open);
      reload();
      return (open ? kCoverageGovOpened : kCoverageGovClosedMsg, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// مفتاح الحي.
  Future<(String, bool)> setAreaOpen(Map<String, dynamic> a, bool open) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      await _repo.setAreaOpen('${a['id']}', open);
      reload();
      return (open ? kCoverageAreaOpened : kCoverageAreaClosedMsg, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
