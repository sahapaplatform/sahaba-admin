import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/core.dart';
import '../../couriers/presentation/courier_labels.dart';
import '../domain/courier_box_repo.dart';

// ageLabel و isLocationStale عايشين فى courier_labels: نفس القاعدة فى شاشة المناديب.
export '../../couriers/presentation/courier_labels.dart' show ageLabel;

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

  /// نص خطأ الإسناد اليدوي (ORDER_NOT_FOUND · INVALID_REQUEST ·
  /// INVALID_STATUS_TRANSITION · COURIER_BUSY): بيتعرض مكان «مفيش مندوب»
  /// بدل رسالة عامة، وبيتمسح مع أي محاولة جديدة أو تحديث.
  final String? assignError;

  const CourierBoxState({
    required this.future,
    this.busy = false,
    this.picker,
    this.pick,
    this.confirmRemove = false,
    this.showMap = false,
    this.confirmCodes = false,
    this.newCodes,
    this.assignError,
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
    Object? assignError = _unset,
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
        assignError: identical(assignError, _unset) ? this.assignError : assignError as String?,
      );

  @override
  List<Object?> get props => [future, busy, picker, pick, confirmRemove, showMap, confirmCodes, newCodes, assignError];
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

  /// بيجيب كل المندوبين المفعّلين ويفتح الاختيار — الفاضي الأول والمشغول بعده بسطر بيقول مشغول.
  /// قبل كده كان بيستبعد المشغول، فلو كل المندوبين معاهم طلبات كان بيطلع «مفيش مندوب فاضي»
  /// من غير أي مخرج للأدمن (أوردر #395، 2026-12-09).
  Future<(String, bool)?> assign(String? currentId) async {
    try {
      final list = (await _repo.couriers())
          .where((k) => k['is_active'] == true && k['id'] != currentId)
          .toList()
        ..sort((a, b) {
          final fa = a['current_order_id'] == null ? 0 : 1;
          final fb = b['current_order_id'] == null ? 0 : 1;
          if (fa != fb) return fa - fb;
          return '${a['courier_number'] ?? ''}'.compareTo('${b['courier_number'] ?? ''}');
        });
      if (list.isEmpty) return (kNoActiveCourier, true);
      emit(state.copyWith(picker: list, pick: null, confirmRemove: false));
      return null;
    } catch (e) {
      return (errText(e), true);
    }
  }

  Future<(String, bool)?> doAssign(String pick) async {
    emit(state.copyWith(picker: null, assignError: null));
    final r = await _run(() => _repo.assign(orderId, pick), kAssignedNotified);
    // رفض السيرفر بيتفضل في الصندوق نفسه كمان، مش في toast بس (صف 8118).
    if (r != null && r.$2 && !isClosed) emit(state.copyWith(assignError: r.$1));
    return r;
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

/// سطر حالة المندوب في قائمة الإسناد: الرقم والاسم، متاح ولا مشغول، وآخر موقع وصله.
/// دالة نقية (من غير ويدجت) عشان الاختبار يغطيها.
String courierPickerLabel(Map<String, dynamic> k, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final at = DateTime.tryParse('${k['last_location_at'] ?? ''}');
  final where = at == null ? kNoLocationYet : 'آخر موقع ${ageLabel(n.difference(at))}';
  // «متاح» بس موقعه قديم: التوزيع مش هيشوفه، فلازم السطر يقول كده بدل «متاح».
  final status = k['current_order_id'] != null
      ? kBusyWithOrder
      : (k['is_available'] != true
            ? kUnavailable
            : (isLocationStale(k['last_location_at'], now: n)
                  ? kAvailableStaleLocation
                  : kAvailable));
  return '#${k['courier_number'] ?? '-'}  ${k['name'] ?? ''}  •  $status  •  $where';
}

