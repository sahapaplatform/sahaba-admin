import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/network/api.dart';

// ===================== الخطة (إضافة/تعديل) =====================
// كل حالة حوار الخطة فى PlanFormState: نوع الفوترة، سلوك تجاوز الحد،
// التفعيل، الدفع الإلكترونى، وحالة الحفظ. النصوص اللى بتتكتب بتفضل فى
// الـcontrollers جوه الشاشة، والكيوبت بياخدها وقت التحقق والحفظ.
// كل الأرقام مكتوبة هنا من الفورم؛ مفيش حاجة ثابتة فى الكود.

class PlanFormState extends Equatable {
  const PlanFormState({
    this.type = 'flat_monthly',
    this.capMode = 'block',
    this.active = true,
    this.online = true,
    this.busy = false,
    this.capEmpty = true,
  });

  final String type;
  final String capMode;
  final bool active;
  final bool online;
  final bool busy;

  /// خانة "أقصى عدد طلبات فى الشهر" فاضية ولا لأ — بتتحكم فى ظهور اختيار
  /// "لو وصل للحد" تحتها، فبتتخزن هنا عشان الشاشة ترسم من غير setState.
  final bool capEmpty;

  bool get hasFlat => type == 'flat_monthly' || type == 'flat_plus_percent';
  bool get hasPct => type != 'flat_monthly';

  PlanFormState copyWith({
    String? type,
    String? capMode,
    bool? active,
    bool? online,
    bool? busy,
    bool? capEmpty,
  }) =>
      PlanFormState(
        type: type ?? this.type,
        capMode: capMode ?? this.capMode,
        active: active ?? this.active,
        online: online ?? this.online,
        busy: busy ?? this.busy,
        capEmpty: capEmpty ?? this.capEmpty,
      );

  @override
  List<Object?> get props => [type, capMode, active, online, busy, capEmpty];
}

/// النصوص اللى الشاشة بتقراها من الـcontrollers.
class PlanInputs {
  const PlanInputs({
    required this.name,
    required this.nameEn,
    required this.description,
    required this.sort,
    required this.price,
    required this.pct,
    required this.fixed,
    required this.min,
    required this.cap,
    required this.capFee,
    required this.term,
    required this.annual,
    required this.grace,
    required this.badgeAr,
    required this.badgeEn,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.priority,
    required this.items,
  });

  final String name;
  final String nameEn;
  final String description;
  final String sort;
  final String price;
  final String pct;
  final String fixed;
  final String min;
  final String cap;
  final String capFee;
  final String term;
  final String annual;
  final String grace;
  final String badgeAr;
  final String badgeEn;
  final String badgeColor;
  final String badgeTextColor;
  final String priority;
  final String items;
}

class PlanFormCubit extends Cubit<PlanFormState> {
  PlanFormCubit(this.plan)
      : super(PlanFormState(
          type: plan?['billing_type'] as String? ?? 'flat_monthly',
          capMode: plan?['over_cap_behavior'] as String? ?? 'block',
          active: plan?['is_active'] != false,
          // التجديد التلقائي ملغي (db/088): الدستور بيقول مفيش دفع تلقائي متكرر، والداتابيز بترفض auto_renew=true.
          online: plan?['allow_online_payment'] != false,
        ));

  final Map<String, dynamic>? plan;

  void setType(String v) => emit(state.copyWith(type: v));

  void setCapMode(String v) => emit(state.copyWith(capMode: v));

  void setActive(bool v) => emit(state.copyWith(active: v));

  void setOnline(bool v) => emit(state.copyWith(online: v));

  void setCapEmpty(bool v) => emit(state.copyWith(capEmpty: v));

  static num? _n(String t) => t.trim().isEmpty ? null : num.tryParse(t.trim());

  String? validate(PlanInputs i) {
    if (i.name.trim().isEmpty) return kPlanNameRequired;
    for (final c in [i.price, i.pct, i.fixed, i.min, i.capFee, i.annual, i.grace, i.priority, i.sort, i.term, i.cap, i.items]) {
      if (c.trim().isNotEmpty && num.tryParse(c.trim()) == null) return kPlanNumberFieldInvalid;
    }
    if ((_n(i.pct) ?? 0) > 100 || (_n(i.annual) ?? 0) > 100) return kPlanPercentInvalid;
    for (final c in [i.price, i.pct, i.fixed, i.min, i.capFee, i.annual, i.grace]) {
      if ((_n(c) ?? 0) < 0) return kNoNegativeNumbers;
    }
    if (i.cap.trim().isNotEmpty && (_n(i.cap) ?? 0) < 1) return kPlanCapInvalid;
    if (i.items.trim().isNotEmpty && (_n(i.items) ?? 0) < 1) return kPlanMaxProductsInvalid;
    final term = _n(i.term) ?? 1;
    if (term < 1 || term > 60) return kPlanDefaultMonthsInvalid;
    if ((_n(i.grace) ?? 0) > 60) return kPlanGraceMax;
    for (final c in [i.badgeColor, i.badgeTextColor]) {
      final t = c.trim();
      if (t.isNotEmpty && !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(t)) return kColorHexInvalid;
    }
    return null;
  }

  Map<String, dynamic> body(PlanInputs i) {
    String? s(String c) => c.trim().isEmpty ? null : c.trim();
    return {
      'name': i.name.trim(),
      'name_en': s(i.nameEn),
      'description': s(i.description),
      'is_active': state.active,
      'sort_order': (_n(i.sort) ?? 0).toInt(),
      'billing_type': state.type,
      'monthly_price': state.hasFlat ? (_n(i.price) ?? 0) : 0,
      'commission_percent': state.hasPct ? (_n(i.pct) ?? 0) : 0,
      'fixed_fee_per_order': state.type == 'percent_plus_fixed' ? (_n(i.fixed) ?? 0) : 0,
      'min_monthly_fee': _n(i.min) ?? 0,
      'monthly_order_cap': _n(i.cap)?.toInt(),
      'over_cap_behavior': state.capMode,
      'over_cap_fee': state.capMode == 'per_order_fee' ? (_n(i.capFee) ?? 0) : 0,
      'annual_discount_percent': state.hasFlat ? (_n(i.annual) ?? 0) : 0,
      'default_term_months': (_n(i.term) ?? 1).toInt(),
      'grace_days': (_n(i.grace) ?? 0).toInt(),
      'auto_renew': false,
      'badge_text_ar': s(i.badgeAr),
      'badge_text_en': s(i.badgeEn),
      'badge_color': s(i.badgeColor),
      'badge_text_color': s(i.badgeTextColor),
      'home_priority': (_n(i.priority) ?? 0).toInt(),
      'max_items': _n(i.items)?.toInt(),
      'allow_online_payment': state.online,
    };
  }

  /// بيرجع true لو اتحفظ. الشاشة هى اللى بتقفل الحوار أو تعرض الخطأ.
  Future<bool> save(PlanInputs i) async {
    emit(state.copyWith(busy: true));
    try {
      if (plan == null) {
        await Api.i.create('plans', body(i));
      } else {
        await Api.i.update('plans', plan!['id'] as String, body(i));
      }
      Api.i.clearCache();
      return true;
    } catch (_) {
      emit(state.copyWith(busy: false));
      rethrow;
    }
  }
}
