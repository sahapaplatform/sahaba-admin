import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/zones_repo.dart';

/// حالة قايمة مناطق التشغيل: الـfuture اللى الـLoader بيرسمه + انتظار أثناء كتابة.
class ZonesState extends Equatable {
  const ZonesState({this.future, this.busy = false});

  final Future<List<Map<String, dynamic>>>? future;
  final bool busy;

  ZonesState copyWith({Future<List<Map<String, dynamic>>>? future, bool? busy}) =>
      ZonesState(future: future ?? this.future, busy: busy ?? this.busy);

  @override
  List<Object?> get props => [future, busy];
}

/// منطق مناطق التشغيل: القايمة، فتح/قفل المنطقة، والمسح.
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

  /// بناخد الـfuture من الـrepo ونديه للـLoader.
  /// بلوك مش سطر سهم، عشان setState/emit مايرجعوش Future بالغلط.
  void load() {
    emit(state.copyWith(future: _repo.list(), busy: false));
  }

  void reload() {
    _repo.clearCache();
    load();
  }

  /// بيقفل/بيفتح المنطقة. بيرجّع (رسالة، فيه خطأ؟) بدل ما الويدجت تمسك استثناء.
  Future<(String, bool)> setOpen(Map<String, dynamic> z, bool open) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      await _repo.setOpen('${z['id']}', open);
      reload();
      return (open ? kZoneOpened : kZoneClosedMsg, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// بيمسح المنطقة بعد تأكيد الشاشة. بيرجّع (رسالة، فيه خطأ؟).
  Future<(String, bool)> remove(Map<String, dynamic> z) async {
    if (state.busy) return ('', false);
    emit(state.copyWith(busy: true));
    try {
      await _repo.remove('${z['id']}');
      reload();
      return (kZoneDeleted, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
