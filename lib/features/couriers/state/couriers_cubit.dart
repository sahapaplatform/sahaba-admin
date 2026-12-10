import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/couriers_repo.dart';

class CouriersState extends Equatable {
  const CouriersState({this.future, this.query = '', this.busy = false});

  final Future<dynamic>? future;

  /// نص البحث اللى بيفلتر القايمة (رقم المندوب، الاسم، التليفون).
  final String query;
  final bool busy;

  CouriersState copyWith({
    Future<dynamic>? future,
    String? query,
    bool? busy,
  }) => CouriersState(
    future: future ?? this.future,
    query: query ?? this.query,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [future, query, busy];
}

/// منطق شاشة المناديب: القايمة، البحث، تشغيل النظام، وإضافة/تعديل/إيقاف مندوب.
class CouriersCubit extends Cubit<CouriersState> {
  final CouriersRepo _repo;

  CouriersCubit({CouriersRepo? repo})
    : _repo = repo ?? const ApiCouriersRepo(),
      super(const CouriersState()) {
    reload();
  }

  CouriersRepo get repo => _repo;

  void reload() => emit(state.copyWith(future: _repo.list()));

  void setQuery(String v) => emit(state.copyWith(query: v.trim()));

  /// فلترة القايمة بنفس منطق الشاشة القديم بالحرف.
  static List<Map<String, dynamic>> filter(
    List<Map<String, dynamic>> all,
    String q,
  ) => q.isEmpty
      ? all
      : all
            .where(
              (k) =>
                  '${k['courier_number']} #${k['courier_number']} ${k['name']} ${k['phone']}'
                      .contains(q),
            )
            .toList();

  Future<(String, bool)?> save(
    Map<String, dynamic> body, {
    Map<String, dynamic>? existing,
  }) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    try {
      if (existing == null) {
        final j = await _repo.create(body);
        reload();
        return ('${j['activation_code']}', false);
      }
      await _repo.update('${existing['id']}', body);
      _repo.clearCache();
      reload();
      return (kSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// كود تفعيل جديد للمندوب. الكود القديم والجلسة الحالية بيتقفلوا.
  Future<(String, bool)> newCode(Map<String, dynamic> k) async {
    emit(state.copyWith(busy: true));
    try {
      final code = await _repo.newCode('${k['id']}');
      return (code, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// «اقفل كل الجلسات»: السيرفر بيزوّد نسخة كود المندوب، فكل توكن قديم بيترفض (401)
  /// والكود نفسه بيفضل شغال: المندوب يدخل بيه ويطلع توكن جديد.
  Future<(String, bool)> revokeSessions(Map<String, dynamic> k) async {
    emit(state.copyWith(busy: true));
    try {
      await _repo.revokeSessions('${k['id']}');
      _repo.clearCache();
      reload();
      return (kCourierRevokeDone, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  Future<(String, bool)> setActive(Map<String, dynamic> k, bool active) async {
    emit(state.copyWith(busy: true));
    try {
      await _repo.update('${k['id']}', {'is_active': active});
      _repo.clearCache();
      reload();
      return (active ? kActivated : kStoppedDone, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// حفظ مستند مندوب. المستندات اختيارية: الحفظ هنا مش بيغيّر أي حالة إسناد.
  Future<(String, bool)> saveDocument(
    Map<String, dynamic> k,
    Map<String, dynamic> body,
  ) async {
    emit(state.copyWith(busy: true));
    try {
      await _repo.saveDocument('${k['id']}', body);
      _repo.clearCache();
      reload();
      return (kDocSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  /// مسح مستند مندوب — بيرجّع الحالة لـ«مش مسجل» وبس.
  Future<(String, bool)> removeDocument(
    Map<String, dynamic> k,
    String type,
  ) async {
    emit(state.copyWith(busy: true));
    try {
      await _repo.removeDocument('${k['id']}', type);
      _repo.clearCache();
      reload();
      return (kDocDeleted, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  Future<(String, bool)> setSystemEnabled(bool v) async {
    emit(state.copyWith(busy: true));
    try {
      await _repo.setSystemEnabled(v);
      _repo.clearCache();
      reload();
      return (v ? kCourierSystemOn : kCourierSystemOff, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
