import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/core.dart';

/// حالة حوار اشتراك المتجر (باقة + مدة + تاريخ نهاية مخصص + الرسوم).
class SubscriptionState extends Equatable {
  final List<Map<String, dynamic>> plans;
  final Map<String, dynamic>? cur;
  final String? plan;
  final int months;
  final DateTime? customEnd;
  final bool busy;

  const SubscriptionState({
    required this.plans,
    this.cur,
    this.plan,
    this.months = 1,
    this.customEnd,
    this.busy = false,
  });

  Map<String, dynamic>? get planRow {
    for (final p in plans) {
      if (p['id'] == plan) return p;
    }
    return null;
  }

  bool get curLive {
    final c = cur;
    if (c == null || c['status'] != 'active') return false;
    final e = DateTime.tryParse('${c['ends_at']}');
    return e != null && e.isAfter(DateTime.now());
  }

  /// الرسوم اللي هتتسجل دلوقتي — نفس معادلة النسخة القديمة بالحرف.
  num get fee {
    final p = planRow;
    if (p == null) return 0;
    final t = '${p['billing_type']}';
    if (t != 'flat_monthly' && t != 'flat_plus_percent') return 0;
    final price = numOf(p['monthly_price']);
    if (customEnd != null) {
      final days = customEnd!.difference(DateTime.now()).inHours / 24;
      return (price * days / 30 * 100).round() / 100;
    }
    final disc = months >= 12 ? numOf(p['annual_discount_percent']) : 0;
    return (price * months * (100 - disc) / 100 * 100).round() / 100;
  }

  SubscriptionState copyWith({String? plan, int? months, DateTime? customEnd, bool? busy, bool clearEnd = false}) =>
      SubscriptionState(
        plans: plans,
        cur: cur,
        plan: plan ?? this.plan,
        months: months ?? this.months,
        customEnd: clearEnd ? null : (customEnd ?? this.customEnd),
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [plan, months, customEnd, busy, cur];
}

/// كل منطق اشتراك المتجر: اختيار الباقة والمدة، حساب الرسوم، والنداء للـAPI.
class SubscriptionCubit extends Cubit<SubscriptionState> {
  final String restaurantId;

  SubscriptionCubit(this.restaurantId, List<Map<String, dynamic>> plans, Map<String, dynamic>? cur)
      : super(_initial(plans, cur));

  /// نفس اختيار النسخة القديمة: باقة الاشتراك الحالي لو موجودة، وإلا أول باقة نشطة.
  static SubscriptionState _initial(List<Map<String, dynamic>> plans, Map<String, dynamic>? cur) {
    final active = plans.where((p) => p['is_active'] == true).toList();
    final same = active.where((p) => p['id'] == cur?['plan_id']).toList();
    final first = same.isNotEmpty ? same.first : (active.isNotEmpty ? active.first : null);
    return SubscriptionState(
      plans: plans,
      cur: cur,
      plan: first?['id'] as String?,
      months: numOf(first?['default_term_months'] ?? 1).toInt().clamp(1, 60),
    );
  }

  void selectPlan(String? v) {
    final next = state.copyWith(plan: v);
    final pr = next.planRow;
    emit(pr == null ? next : next.copyWith(months: numOf(pr['default_term_months']).toInt().clamp(1, 60)));
  }

  void selectMonths(int m) => emit(state.copyWith(months: m, clearEnd: true));

  void setCustomEnd(DateTime d) => emit(state.copyWith(customEnd: d));

  /// مفتاح رسالة لو فيه مشكلة، أو null لو جاهز.
  String? validate() {
    if (state.plan == null) return kPickPlan;
    if (state.customEnd != null && !state.customEnd!.isAfter(DateTime.now())) return kEndMustBeFuture;
    return null;
  }

  /// null لو نجح، أو نص الخطأ للعرض.
  Future<String?> submit(String mode, {required String note}) async {
    emit(state.copyWith(busy: true));
    try {
      await Api.i.post('subscriptions', {
        'restaurant_id': restaurantId,
        'plan_id': state.plan,
        'mode': mode,
        'term_months': state.customEnd == null ? state.months : null,
        'ends_at': state.customEnd?.toUtc().toIso8601String(),
        'payment_note': note.isEmpty ? null : note,
      }..removeWhere((k, v) => v == null));
      Api.i.clearCache();
      return null;
    } catch (e) {
      emit(state.copyWith(busy: false));
      return errText(e);
    }
  }
}
