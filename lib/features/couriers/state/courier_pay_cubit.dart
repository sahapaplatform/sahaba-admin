import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/courier_pay_repo.dart';

/// صف أجر جوه الشاشة: مفتاح ثابت للربط بالـcontrollers، المحافظة،
/// وهل الصف ده متسجل على السيرفر بالفعل. القيم اللى فى الخانات بتتقرا
/// من الشاشة وقت الحفظ، فمش متخزنة هنا.
class CourierPayRowData extends Equatable {
  const CourierPayRowData({
    required this.key,
    this.govId,
    this.saved = false,
    this.pay = const {},
  });

  final int key;
  final int? govId;
  final bool saved;
  final Map<String, String> pay;

  CourierPayRowData copyWith({int? govId, bool? saved}) => CourierPayRowData(
    key: key,
    govId: govId ?? this.govId,
    saved: saved ?? this.saved,
    pay: pay,
  );

  @override
  List<Object?> get props => [key, govId, saved, pay];
}

/// الداتا اللى بترجع من السيرفر: المحافظات، الأجر الافتراضي، وتجاوزات المحافظات.
class CourierPayData extends Equatable {
  const CourierPayData({
    required this.govs,
    required this.def,
    required this.rows,
    this.exDef = const {},
    this.exRows = const {},
  });

  static const empty = CourierPayData(govs: [], def: {}, rows: []);

  final List<Map<String, dynamic>> govs;
  final Map<String, String> def;
  final List<CourierPayRowData> rows;

  /// استثناءات الحالات غير الناجحة: الافتراضي، وأي محافظة ليها استثناء خاص.
  final Map<String, String> exDef;
  final Map<int, Map<String, String>> exRows;

  @override
  List<Object?> get props => [govs, def, rows, exDef, exRows];
}

class CourierPayState extends Equatable {
  const CourierPayState({
    required this.future,
    this.busy = false,
    this.rows = const [],
    this.def = const {},
  });

  final Future<CourierPayData> future;
  final bool busy;

  /// نفس صفوف الداتا، بس هى المرجع بعد الإضافة/الحذف/تغيير المحافظة.
  final List<CourierPayRowData> rows;
  final Map<String, String> def;

  CourierPayState copyWith({
    Future<CourierPayData>? future,
    bool? busy,
    List<CourierPayRowData>? rows,
    Map<String, String>? def,
  }) => CourierPayState(
    future: future ?? this.future,
    busy: busy ?? this.busy,
    rows: rows ?? this.rows,
    def: def ?? this.def,
  );

  @override
  List<Object?> get props => [future, busy, rows, def];
}

/// منطق أجر المندوب: تحميل، إضافة/حذف تجاوز محافظة، والحفظ.
/// كل الدوال اللى بترجع (رسالة، هل هى خطأ؟) الشاشة بتطلّعها toast.
class CourierPayCubit extends Cubit<CourierPayState> {
  CourierPayCubit({CourierPayRepo? repo})
    : _repo = repo ?? const ApiCourierPayRepo(),
      super(
        CourierPayState(
          future: Future<CourierPayData>.value(CourierPayData.empty),
        ),
      ) {
    reload();
  }

  final CourierPayRepo _repo;
  int _next = 1;

  Future<CourierPayData> _fetch() {
    final f = _repo.load().then((snap) {
      // صف لكل محافظة من `governorates` (مش بس اللي ليه مفتاح محفوظ)، عشان
      // الشاشة تعرض الـ27 كلهم. اللي ليه `courier_pay:<id>` بياخد قيمه،
      // واللي مالهوش بيفضل فاضي وبياخد الافتراضي لحد ما يتحفظ له رقم.
      final stored = <int, Map<String, String>>{
        for (final r in snap.rows)
          if (r.govId != null) r.govId!: r.pay,
      };
      return CourierPayData(
        govs: snap.govs,
        def: snap.def,
        rows: [
          for (final g in snap.govs)
            if (g['id'] is int)
              CourierPayRowData(
                key: _next++,
                govId: g['id'] as int,
                saved: stored.containsKey(g['id']),
                pay: stored[g['id']] ?? const {},
              ),
        ],
        exDef: snap.exDef,
        exRows: snap.exRows,
      );
    });
    f.then((d) {
      if (!isClosed) emit(state.copyWith(rows: d.rows, def: d.def));
    }, onError: (_) {});
    return f;
  }

  void reload() => emit(state.copyWith(future: _fetch()));



  static bool _ok(String? t) {
    final s = (t ?? '').trim();
    return s.isNotEmpty && num.tryParse(s) != null && num.parse(s) >= 0;
  }

  /// [key] = 0 للصف الافتراضي. بيرجع رسالة الحفظ أو رسالة الخطأ.
  Future<(String, bool)?> save({
    required int key,
    int? govId,
    required Map<String, String> pay,
  }) async {
    if (state.busy) return null;
    if (![
      pay['per_km_pickup'],
      pay['pickup_fee'],
      pay['per_km_delivery'],
      pay['delivery_fee'],
      pay['order_fee'],
    ].every(_ok)) {
      return (kCourierPayNumbersInvalid, true);
    }
    if (govId == null && key != 0) return (kPickGovernorateFirst, true);
    emit(state.copyWith(busy: true));
    try {
      await _repo.save(govId: govId, pay: pay);
      _repo.clearCache();
      if (key != 0) {
        emit(
          state.copyWith(
            rows: [
              for (final r in state.rows)
                r.key == key ? r.copyWith(saved: true) : r,
            ],
          ),
        );
      }
      return (kSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  /// حفظ سعر الأرجل غير الناجحة. [govId] = null للافتراضي.
  /// بعد الحفظ بنعمل reload عشان اللي على الشاشة يبقى اللي على السيرفر.
  Future<(String, bool)?> saveException({
    int? govId,
    required Map<String, String> ex,
  }) async {
    if (state.busy) return null;
    final keys = ['per_km_pickup', 'pickup_fee', 'per_km_outbound', 'per_km_return'];
    if (!keys.every((k) => _ok(ex[k]))) {
      return (kCourierPayExceptionNumbersInvalid, true);
    }
    emit(state.copyWith(busy: true));
    try {
      await _repo.saveException(govId: govId, ex: ex);
      _repo.clearCache();
      return (kSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
      reload();
    }
  }

  /// بيشيل الصف، ولو كان متسجل بيمسح تجاوز المحافظة من السيرفر الأول.
  /// بيرجع رسالة لو حصل خطأ (الصف بيفضل مكانه وقتها).
  Future<(String, bool)?> remove(int key) async {
    CourierPayRowData? row;
    for (final r in state.rows) {
      if (r.key == key) row = r;
    }
    if (row == null) return null;
    final govId = row.govId;
    if (row.saved && govId != null) {
      try {
        await _repo.remove(govId);
        _repo.clearCache();
      } catch (e) {
        return (errText(e), true);
      }
    }
    emit(
      state.copyWith(
        rows: [
          for (final r in state.rows)
            if (r.key != key) r,
        ],
      ),
    );
    return null;
  }
}
