import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';

/// النصوص اللى حوار الكوبون بيقراها من الـcontrollers وقت التحقق والحفظ.
class CouponFormInputs {
  const CouponFormInputs({
    required this.code,
    required this.value,
    required this.minOrder,
    required this.limit,
  });

  final String code;
  final String value;
  final String minOrder;
  final String limit;
}

class CouponFormState extends Equatable {
  const CouponFormState({
    this.rid,
    this.type = 'percentage',
    this.active = true,
    this.exp,
  });

  /// المتجر اللى الكوبون بيخصه (null = مفيش اختيار لسه).
  final String? rid;
  final String type;
  final bool active;
  final DateTime? exp;

  CouponFormState copyWith({
    String? rid,
    bool clearRid = false,
    String? type,
    bool? active,
    DateTime? exp,
    bool clearExp = false,
  }) => CouponFormState(
    rid: clearRid ? null : (rid ?? this.rid),
    type: type ?? this.type,
    active: active ?? this.active,
    exp: clearExp ? null : (exp ?? this.exp),
  );

  @override
  List<Object?> get props => [rid, type, active, exp];
}

/// منطق فورم الكوبون: المتجر، النوع، تاريخ الانتهاء، التحقق، وبناء الجسم.
class CouponFormCubit extends Cubit<CouponFormState> {
  CouponFormCubit({Map<String, dynamic>? src, String? defaultRid})
    : super(
        CouponFormState(
          rid: (src?['restaurant_id'] as String?) ?? defaultRid,
          type: '${src?['discount_type'] ?? 'percentage'}',
          active: src?['is_active'] != false,
          exp: src?['expires_at'] == null
              ? null
              : DateTime.tryParse('${src!['expires_at']}')?.toLocal(),
        ),
      );

  void setRid(String? v) =>
      emit(v == null ? state.copyWith(clearRid: true) : state.copyWith(rid: v));

  void setType(String v) => emit(state.copyWith(type: v));

  void setActive(bool v) => emit(state.copyWith(active: v));

  void setExp(DateTime? v) =>
      emit(v == null ? state.copyWith(clearExp: true) : state.copyWith(exp: v));

  String? validate(CouponFormInputs i) {
    final v = num.tryParse(i.value.trim());
    final m = num.tryParse(i.minOrder.trim()) ?? 0;
    final lim = i.limit.trim().isEmpty ? null : int.tryParse(i.limit.trim());
    final bad =
        i.code.trim().length < 2 ||
        v == null ||
        v <= 0 ||
        (state.type == 'percentage' && v > 100) ||
        m < 0 ||
        (i.limit.trim().isNotEmpty && (lim == null || lim <= 0)) ||
        state.rid == null;
    return bad ? kCouponsInvalid : null;
  }

  Map<String, dynamic> body(CouponFormInputs i) => {
    'code': i.code.trim().toUpperCase(),
    'discount_type': state.type,
    'discount_value': num.tryParse(i.value.trim()),
    'min_order_amount': num.tryParse(i.minOrder.trim()) ?? 0,
    'usage_limit': i.limit.trim().isEmpty ? null : int.tryParse(i.limit.trim()),
    'expires_at': state.exp?.toUtc().toIso8601String(),
    'is_active': state.active,
  };
}
