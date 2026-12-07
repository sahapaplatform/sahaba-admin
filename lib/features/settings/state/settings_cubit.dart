import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/network/api.dart';

// ===================== رسوم العميل (الإعدادات) =====================
// كل حالة الشاشة فى SettingsState: القيم المحمّلة، صفوف المحافظات، قائمة
// المحافظات، وحالة الحفظ. النصوص اللى بيكتبها الأدمن بتفضل فى
// TextEditingController جوه الشاشة (زى الأول)، والكيوبت بيستقبلها وقت
// التحقق والحفظ. التحقق وقاعدة "الافتراضى العام + تجاوز لكل محافظة" هنا.

/// صف تجاوز لمحافظة: المحافظة المختارة + القيم الابتدائية اللى اتقرت من
/// السيرفر. الكتابة بعد كده بتفضل فى الـcontrollers جوه الشاشة.
class GovFeeDraft extends Equatable {
  const GovFeeDraft(this.id, {this.govId, this.pct = '', this.fixed = ''});
  final int id;
  final int? govId;
  final String pct;
  final String fixed;

  GovFeeDraft withGov(int? v) => GovFeeDraft(id, govId: v, pct: pct, fixed: fixed);

  @override
  List<Object?> get props => [id, govId, pct, fixed];
}

/// القيم اللى الشاشة بتقراها من الـcontrollers وقت التحقق/الحفظ.
class SettingsInputs {
  const SettingsInputs({
    required this.gwPct,
    required this.gwFixed,
    required this.offerSecs,
    required this.locSecs,
    required this.support,
  });

  final String gwPct;
  final String gwFixed;
  final String offerSecs;
  final String locSecs;
  final String support;
}

class SettingsState extends Equatable {
  const SettingsState({
    this.future,
    this.vals,
    this.rows = const [],
    this.govs = const [],
    this.busy = false,
    this.nextRowId = 0,
  });

  final Future<dynamic>? future;

  /// المفاتيح المحمّلة من admin/settings — الشاشة بتستخدمها مرة واحدة
  /// عشان تملّى الـcontrollers، مش مصدر حقيقة بعد كده.
  final Map<String, String>? vals;
  final List<GovFeeDraft> rows;
  final List<Map<String, dynamic>> govs;
  final bool busy;
  final int nextRowId;

  SettingsState copyWith({
    Future<dynamic>? future,
    Map<String, String>? vals,
    List<GovFeeDraft>? rows,
    List<Map<String, dynamic>>? govs,
    bool? busy,
    int? nextRowId,
  }) =>
      SettingsState(
        future: future ?? this.future,
        vals: vals ?? this.vals,
        rows: rows ?? this.rows,
        govs: govs ?? this.govs,
        busy: busy ?? this.busy,
        nextRowId: nextRowId ?? this.nextRowId,
      );

  @override
  List<Object?> get props => [future, vals, rows, govs, busy, nextRowId];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState()) {
    load();
    loadGovernorates();
  }

  /// تحميل admin/settings. الـfuture نفسه بيفضل فى الحالة عشان Loader
  /// يعرض التحميل/الفشل وزرار الإعادة زى الأول.
  void load() {
    final f = Api.i.get('settings');
    emit(state.copyWith(future: f));
    f.then((j) {
      if (isClosed) return;
      final vals = _valsOf(j);
      emit(state.copyWith(
        vals: vals,
        rows: state.rows.isEmpty ? _rowsOf(vals, state.nextRowId) : state.rows,
        nextRowId: state.rows.isEmpty ? _rowsOf(vals, state.nextRowId).length : state.nextRowId,
      ));
    }).catchError((_) {});
  }

  void loadGovernorates() {
    Api.i.get('governorates').then((j) {
      if (isClosed) return;
      emit(state.copyWith(
          govs: (((j as Map)['governorates']) as List).cast<Map<String, dynamic>>()));
    }).catchError((_) {});
  }

  void addRow() => emit(state.copyWith(
        rows: [...state.rows, GovFeeDraft(state.nextRowId)],
        nextRowId: state.nextRowId + 1,
      ));

  void removeRow(int id) =>
      emit(state.copyWith(rows: [for (final r in state.rows) if (r.id != id) r]));

  void setRowGov(int id, int? govId) => emit(state.copyWith(
      rows: [for (final r in state.rows) r.id == id ? r.withGov(govId) : r]));

  /// بيرجع مفتاح رسالة الخطأ، أو null لو كل القيم سليمة.
  String? validate(SettingsInputs i) {
    if (!_validNum(i.gwPct.trim()) || !_validNum(i.gwFixed.trim())) {
      return kSettingsGatewayFeeInvalid;
    }
    final secs = int.tryParse(i.offerSecs.trim());
    if (secs == null || secs < 30 || secs > 900) return kSettingsOfferSecondsInvalid;
    final locSecs = int.tryParse(i.locSecs.trim());
    if (locSecs == null || locSecs < 15 || locSecs > 300) return kSettingsLocationIntervalInvalid;
    final sup = i.support.trim().replaceAll(RegExp(r'[\s+]'), '');
    if (sup.isNotEmpty && !RegExp(r'^\d{10,15}$').hasMatch(sup)) return kSettingsSupportPhoneInvalid;
    return null;
  }

  /// الحفظ. بيرجع بعد ما السيرفر يرد؛ الشاشة هى اللى بتعرض الرسالة.
  Future<void> save(SettingsInputs i) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      // deprecated: fees.customer_pct / fees.customer_fixed / fees.customer_by_gov مش بيتقرأوا في أي
      // حساب (لا سعر توصيل ولا رسوم خدمة) — المصدر الحقيقي private.delivery_fee_for في sahaba-db.
      // الصفوف سايبينها في platform_settings زي ما هي، بس مش بنكتبها ولا بنعرضها، عشان محدش
      // يفتكر إن رقمه شغال. الـPUT بيحدّث المفاتيح اللي بيبعتها بس، فالباقي مالوش أثر.
      await Api.i.put('settings', {
        'fees.gateway_pct': i.gwPct.trim(),
        'fees.gateway_fixed': i.gwFixed.trim(),
        'courier.offer_seconds': '${int.tryParse(i.offerSecs.trim())}',
        'courier.location_seconds': '${int.tryParse(i.locSecs.trim())}',
        'support_whatsapp': i.support.trim(),
      });
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  static bool _validNum(String t) => t.isNotEmpty && num.tryParse(t) != null && num.parse(t) >= 0;

  static Map<String, String> _valsOf(dynamic j) {
    final rows = ((j as Map)['settings'] as List).cast<Map>();
    return {for (final r in rows) '${r['key']}': '${r['value']}'};
  }

  static List<GovFeeDraft> _rowsOf(Map<String, String> vals, int startId) {
    final out = <GovFeeDraft>[];
    final raw = vals['fees.customer_by_gov'];
    if (raw == null) return out;
    try {
      final m = jsonDecode(raw) as Map;
      var id = startId;
      m.forEach((k, v) {
        final govId = int.tryParse('$k');
        if (govId != null) {
          out.add(GovFeeDraft(id++,
              govId: govId, pct: '${(v as Map)['pct'] ?? ''}', fixed: '${v['fixed'] ?? ''}'));
        }
      });
    } catch (_) {}
    return out;
  }
}
