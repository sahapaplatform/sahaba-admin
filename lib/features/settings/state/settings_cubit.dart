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
//
// الحقول المالية كلها بتتقرا من `platform_settings` عن طريق `admin/settings`
// ومفيش رقم مالى مكتوب فى الكود كافتراضى: لو المفتاح مش موجود فى السيرفر
// الحقل بيفضل فاضى، والفاضى مش بيتحفظ (يعنى مش بيكتب قيمة من دماغه).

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
    required this.custPct,
    required this.custFixed,
    required this.gwPct,
    required this.gwFixed,
    required this.offerSecs,
    required this.locSecs,
    required this.support,
    required this.rows,
    this.taxPct = '',
    this.acceptMinutes = '',
    this.graceDays = '',
    this.debtCap = '',
  });

  final String custPct;
  final String custFixed;
  final String gwPct;
  final String gwFixed;
  final String offerSecs;
  final String locSecs;
  final String support;
  final List<({int? govId, String pct, String fixed})> rows;

  /// tax.default_pct — نسبة الضريبة الافتراضية.
  final String taxPct;

  /// order_accept_minutes — نافذة قبول المتجر للطلب.
  final String acceptMinutes;

  /// subscription_grace_days — أيام السماح الافتراضية للاشتراك.
  final String graceDays;

  /// merchant_debt_cap — سقف مديونية المتجر.
  final String debtCap;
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
    // الفاضى معناه "مش بغيّره" — مش رقم غلط. الرقم اللى مكتوب لازم يكون سليم.
    if (!_validOrEmpty(i.custPct) || !_validOrEmpty(i.custFixed)) {
      return kSettingsNumbersInvalid;
    }
    if (!_validOrEmpty(i.gwPct) || !_validOrEmpty(i.gwFixed)) {
      return kSettingsGatewayFeeInvalid;
    }
    final secs = int.tryParse(i.offerSecs.trim());
    if (secs == null || secs < 30 || secs > 900) return kSettingsOfferSecondsInvalid;
    final locSecs = int.tryParse(i.locSecs.trim());
    if (locSecs == null || locSecs < 15 || locSecs > 300) return kSettingsLocationIntervalInvalid;
    final sup = i.support.trim().replaceAll(RegExp(r'[\s+]'), '');
    if (sup.isNotEmpty && !RegExp(r'^\d{10,15}$').hasMatch(sup)) return kSettingsSupportPhoneInvalid;
    if (i.taxPct.trim().isNotEmpty) {
      final t = num.tryParse(i.taxPct.trim());
      if (t == null || t < 0 || t > 100) return kSettingsTaxInvalid;
    }
    if (i.acceptMinutes.trim().isNotEmpty) {
      final a = int.tryParse(i.acceptMinutes.trim());
      if (a == null || a < 1 || a > 120) return kSettingsAcceptMinutesInvalid;
    }
    if (i.graceDays.trim().isNotEmpty) {
      final g = int.tryParse(i.graceDays.trim());
      if (g == null || g < 0 || g > 90) return kSettingsGraceDaysInvalid;
    }
    if (i.debtCap.trim().isNotEmpty && !_validNum(i.debtCap.trim())) {
      return kSettingsDebtCapInvalid;
    }
    final seen = <int>{};
    for (final r in i.rows) {
      if (r.govId == null || !_validNum(r.pct.trim()) || !_validNum(r.fixed.trim())) {
        return kSettingsGovernorateRowIncomplete;
      }
      if (!seen.add(r.govId!)) return kSettingsGovernorateDuplicate;
    }
    return null;
  }

  /// الحفظ. بيرجع مفاتيح السيرفر ما حفظهاش (فاضية = كله اتحفظ).
  ///
  /// بعد الـPUT بنقرا الإعدادات تانى من السيرفر ونقارن: الـAPI بيرشّح أي
  /// مفتاح مش فى قائمة المسموح بـ**سكوت** (بدون خطأ)، فلو مش بنقارن الحفظ
  /// بيبان ناجح وهو ماحفظش حاجة. القراءة التانية كمان بتخلّى الشاشة تعرض
  /// القيمة اللى السيرفر شايفها فوراً.
  Future<List<String>> save(SettingsInputs i) async {
    if (state.busy) return const [];
    emit(state.copyWith(busy: true));
    try {
      final body = <String, dynamic>{};
      void put(String k, String v) {
        final t = v.trim();
        if (t.isNotEmpty) body[k] = t;
      }

      // مفاتيح الأعداد الصحيحة: الفاضى مش بيتبعت (مش بنبعت "null").
      void putInt(String k, String v) {
        final n = int.tryParse(v.trim());
        if (n != null) body[k] = '$n';
      }

      final byGov = {
        for (final r in i.rows) '${r.govId}': {'pct': r.pct.trim(), 'fixed': r.fixed.trim()},
      };
      put('fees.customer_pct', i.custPct);
      put('fees.customer_fixed', i.custFixed);
      put('fees.gateway_pct', i.gwPct);
      put('fees.gateway_fixed', i.gwFixed);
      // JSON مش رقم: بيتخزن كنص، ودايماً بنبعته (فاضى = مسح كل التجاوزات).
      body['fees.customer_by_gov'] = jsonEncode(byGov);
      putInt('courier.offer_seconds', i.offerSecs);
      putInt('courier.location_seconds', i.locSecs);
      put('support_whatsapp', i.support.trim().replaceAll(RegExp(r'[\s+]'), ''));
      put('tax.default_pct', i.taxPct);
      putInt('order_accept_minutes', i.acceptMinutes);
      putInt('subscription_grace_days', i.graceDays);
      put('merchant_debt_cap', i.debtCap);

      if (body.isEmpty) return const [];
      await Api.i.put('settings', body);
      final fresh = await _readVals();
      final rejected = <String>[
        for (final e in body.entries)
          if (!_same(e.key, '${e.value}', fresh[e.key] ?? '')) e.key
      ];
      if (!isClosed) emit(state.copyWith(vals: fresh));
      return rejected;
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  static Future<Map<String, String>> _readVals() async => _valsOf(await Api.i.get('settings'));

  /// مقارنة القيمة اللى بعتناها باللى السيرفر رجّعه. مفتاح JSON بيتقارن
  /// بعد الفك (السيرفر ممكن يعيد ترتيب/تنسيق النص).
  static bool _same(String key, String sent, String got) {
    if (key == 'fees.customer_by_gov') {
      try {
        return jsonEncode(jsonDecode(sent)) == jsonEncode(jsonDecode(got));
      } catch (_) {
        return false;
      }
    }
    return sent.trim() == got.trim();
  }

  static bool _validOrEmpty(String t) => t.trim().isEmpty || _validNum(t.trim());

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
