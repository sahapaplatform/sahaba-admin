import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/core.dart';
import '../domain/courier_box_repo.dart';

const Object _unset = Object();

/// حالة صندوق مندوب الطلب: بيانات المندوب، اختيار مندوب، والتأكيدات.
class CourierBoxState extends Equatable {
  final Future<dynamic> future;
  final bool busy;
  final List<Map<String, dynamic>>? picker;
  final String? pick;
  final bool confirmRemove;
  final bool showMap;
  final bool confirmCodes;
  final Map<String, dynamic>? newCodes;

  const CourierBoxState({
    required this.future,
    this.busy = false,
    this.picker,
    this.pick,
    this.confirmRemove = false,
    this.showMap = false,
    this.confirmCodes = false,
    this.newCodes,
  });

  CourierBoxState copyWith({
    Future<dynamic>? future,
    bool? busy,
    Object? picker = _unset,
    Object? pick = _unset,
    bool? confirmRemove,
    bool? showMap,
    bool? confirmCodes,
    Object? newCodes = _unset,
  }) =>
      CourierBoxState(
        future: future ?? this.future,
        busy: busy ?? this.busy,
        picker: identical(picker, _unset) ? this.picker : picker as List<Map<String, dynamic>>?,
        pick: identical(pick, _unset) ? this.pick : pick as String?,
        confirmRemove: confirmRemove ?? this.confirmRemove,
        showMap: showMap ?? this.showMap,
        confirmCodes: confirmCodes ?? this.confirmCodes,
        newCodes: identical(newCodes, _unset) ? this.newCodes : newCodes as Map<String, dynamic>?,
      );

  @override
  List<Object?> get props => [future, busy, picker, pick, confirmRemove, showMap, confirmCodes, newCodes];
}

/// منطق صندوق المندوب: إسناد/نقل/سحب المندوب وإعادة توليد الأكواد.
/// كل الدوال اللى بترجع (رسالة، هل هى خطأ؟) الويدجت بيطلّعها toast.
class CourierBoxCubit extends Cubit<CourierBoxState> {
  final String orderId;
  final CourierBoxRepo _repo;

  CourierBoxCubit(this.orderId, {CourierBoxRepo? repo})
      : _repo = repo ?? const ApiCourierBoxRepo(),
        super(CourierBoxState(future: (repo ?? const ApiCourierBoxRepo()).info(orderId)));

  void reload() => emit(state.copyWith(future: _repo.info(orderId)));

  void toggleMap() => emit(state.copyWith(showMap: !state.showMap));

  void setPick(String? v) => emit(state.copyWith(pick: v));

  void cancelPicker() => emit(state.copyWith(picker: null));

  void startRemove() => emit(state.copyWith(confirmRemove: true, picker: null));

  void cancelRemove() => emit(state.copyWith(confirmRemove: false));

  void startCodes() => emit(state.copyWith(confirmCodes: true, newCodes: null));

  void cancelCodes() => emit(state.copyWith(confirmCodes: false));

  void dismissCodes() => emit(state.copyWith(newCodes: null));

  /// بيجيب المندوبين الفاضيين ويفتح الاختيار. بيرجع رسالة لو مفيش ولا واحد.
  Future<(String, bool)?> assign(String? currentId) async {
    try {
      final list = (await _repo.couriers())
          .where((k) => k['is_active'] == true && k['current_order_id'] == null && k['id'] != currentId)
          .toList();
      if (list.isEmpty) return (kNoFreeCourier, true);
      emit(state.copyWith(picker: list, pick: null, confirmRemove: false));
      return null;
    } catch (e) {
      return (errText(e), true);
    }
  }

  Future<(String, bool)?> doAssign(String pick) async {
    emit(state.copyWith(picker: null));
    return _run(() => _repo.assign(orderId, pick), kAssignedNotified);
  }

  Future<(String, bool)?> doRemove() async {
    emit(state.copyWith(confirmRemove: false));
    return _run(() => _repo.unassign(orderId), kWithdrawnFromCourier);
  }

  /// تبديل مين بيوصّل. الرفض من السيرفر بيرجع برسالته العربي (hint) وبيتعرض زي ما هو.
  Future<(String, bool)?> doDeliveryBy(String value, {String? reason}) =>
      _run(() => _repo.setDeliveryBy(orderId, value, reason: reason), kDeliveryBySwitched);

  Future<(String, bool)?> doReissue() async {
    emit(state.copyWith(confirmCodes: false, busy: true));
    try {
      final r = await _repo.reissueCodes(orderId);
      emit(state.copyWith(newCodes: r));
      return (kNewCodesDone, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
      reload();
    }
  }

  Future<(String, bool)?> _run(Future<dynamic> Function() fn, String ok) async {
    emit(state.copyWith(busy: true));
    try {
      await fn();
      _repo.clearCache();
      return (ok, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
      reload();
    }
  }
}
