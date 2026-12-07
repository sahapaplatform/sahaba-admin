import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/discounts_repo.dart';

/// النصوص اللى الشاشة بتقراها من الـcontrollers وقت التحقق والحفظ.
class DiscountFormInputs {
  const DiscountFormInputs({
    required this.title,
    required this.value,
    required this.labelAr,
    required this.labelEn,
    required this.bgHex,
    required this.fgHex,
    required this.minOrder,
    required this.maxDisc,
  });

  final String title;
  final String value;
  final String labelAr;
  final String labelEn;
  final String bgHex;
  final String fgHex;
  final String minOrder;
  final String maxDisc;
}

/// حالة حوار الخصم: النوع، المموّل، المنتجات المختارة، المواعيد، ولون البادج.
class DiscountFormState extends Equatable {
  const DiscountFormState({
    this.rid,
    this.type = 'percentage',
    this.fundedBy = 'restaurant',
    this.active = true,
    this.wholeMenu = true,
    this.chosen = const {},
    this.starts,
    this.ends,
    this.bgOpacity = 100,
    this.items = const [],
    this.itemsFor,
    this.loadingItems = false,
    this.itemQuery = '',
  });

  /// المتجر اللى الخصم بيخصه (null = كل المتاجر).
  final String? rid;
  final String type;
  final String fundedBy;
  final bool active;
  final bool wholeMenu;
  final Set<String> chosen;
  final DateTime? starts;
  final DateTime? ends;
  final double bgOpacity;
  final List<Map<String, dynamic>> items;
  final String? itemsFor;
  final bool loadingItems;
  final String itemQuery;

  List<Map<String, dynamic>> get shownItems => itemQuery.trim().isEmpty
      ? items
      : items
          .where((it) => '${it['name'] ?? ''}'.toLowerCase().contains(itemQuery.trim().toLowerCase()))
          .toList();

  DiscountFormState copyWith({
    String? rid,
    bool clearRid = false,
    String? type,
    String? fundedBy,
    bool? active,
    bool? wholeMenu,
    Set<String>? chosen,
    DateTime? starts,
    bool clearStarts = false,
    DateTime? ends,
    bool clearEnds = false,
    double? bgOpacity,
    List<Map<String, dynamic>>? items,
    String? itemsFor,
    bool? loadingItems,
    String? itemQuery,
  }) =>
      DiscountFormState(
        rid: clearRid ? null : (rid ?? this.rid),
        type: type ?? this.type,
        fundedBy: fundedBy ?? this.fundedBy,
        active: active ?? this.active,
        wholeMenu: wholeMenu ?? this.wholeMenu,
        chosen: chosen ?? this.chosen,
        starts: clearStarts ? null : (starts ?? this.starts),
        ends: clearEnds ? null : (ends ?? this.ends),
        bgOpacity: bgOpacity ?? this.bgOpacity,
        items: items ?? this.items,
        itemsFor: itemsFor ?? this.itemsFor,
        loadingItems: loadingItems ?? this.loadingItems,
        itemQuery: itemQuery ?? this.itemQuery,
      );

  @override
  List<Object?> get props =>
      [rid, type, fundedBy, active, wholeMenu, chosen, starts, ends, bgOpacity, items, itemsFor, loadingItems, itemQuery];
}

/// منطق حوار الخصم (إضافة/تعديل): الاختيارات، تحميل منتجات المتجر، التحقق، وبناء الـbody.
/// الحوار بيرسم DiscountFormState بس، والنصوص بتفضل فى الـcontrollers.
class DiscountFormCubit extends Cubit<DiscountFormState> {
  DiscountFormCubit({Map<String, dynamic>? discount, String? restaurantId, DiscountsRepo? repo})
      : _repo = repo ?? const ApiDiscountsRepo(),
        super(_initial(discount, restaurantId)) {
    if (state.rid != null && !state.wholeMenu) _loadItems();
  }

  final DiscountsRepo _repo;

  static DiscountFormState _initial(Map<String, dynamic>? src, String? restaurantId) {
    final chosen = <String>{
      for (final x in '${src?['menu_item_ids'] ?? ''}'.split(',')) if (x.trim().isNotEmpty) x.trim()
    };
    final rawBg = '${src?['badge_color'] ?? ''}';
    return DiscountFormState(
      rid: src == null ? restaurantId : src['restaurant_id'] as String?,
      type: '${src?['discount_type'] ?? 'percentage'}',
      fundedBy: '${src?['funded_by'] ?? 'restaurant'}',
      active: src?['is_active'] != false,
      chosen: chosen,
      wholeMenu: chosen.isEmpty,
      starts: src?['starts_at'] == null ? null : DateTime.tryParse('${src!['starts_at']}')?.toLocal(),
      ends: src?['ends_at'] == null ? null : DateTime.tryParse('${src!['ends_at']}')?.toLocal(),
      bgOpacity: rawBg.length == 9
          ? ((int.tryParse(rawBg.substring(7, 9), radix: 16) ?? 255) / 255 * 100).roundToDouble()
          : 100,
    );
  }

  void setRid(String? v) {
    emit(state.copyWith(rid: v, clearRid: v == null));
    if (v == null) {
      emit(state.copyWith(wholeMenu: true, chosen: const {}));
      return;
    }
    emit(state.copyWith(itemQuery: ''));
    if (!state.wholeMenu) _loadItems();
  }

  void setWholeMenu(bool v) {
    emit(state.copyWith(wholeMenu: v));
    if (!v) _loadItems();
  }

  Future<void> _loadItems() async {
    final want = state.rid;
    if (want == null || state.itemsFor == want || state.loadingItems) return;
    emit(state.copyWith(loadingItems: true));
    try {
      final r = await _repo.items(want);
      if (isClosed) return;
      emit(state.copyWith(items: r, itemsFor: want, loadingItems: false));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(items: const [], itemsFor: want, loadingItems: false));
    }
  }

  void setItemQuery(String v) => emit(state.copyWith(itemQuery: v));

  void toggleItem(String id) {
    final c = {...state.chosen};
    if (!c.remove(id)) c.add(id);
    emit(state.copyWith(chosen: c));
  }

  void selectAll() => emit(state.copyWith(chosen: {for (final it in state.items) it['id'] as String}));

  void clearChosen() => emit(state.copyWith(chosen: const {}));

  void setType(String v) => emit(state.copyWith(type: v));

  void setFundedBy(String v) => emit(state.copyWith(fundedBy: v));

  void setActive(bool v) => emit(state.copyWith(active: v));

  void setStarts(DateTime? v) => emit(state.copyWith(starts: v, clearStarts: v == null));

  void setEnds(DateTime? v) => emit(state.copyWith(ends: v, clearEnds: v == null));

  void setOpacity(double v) => emit(state.copyWith(bgOpacity: v));

  /// نفس تحقق الفورم القديم بالظبط. null = تمام.
  String? validate(DiscountFormInputs i) {
    final v = num.tryParse(i.value.trim());
    if (v == null || v <= 0) return kDiscountValueEmpty;
    if (state.type == 'percentage' && v > 99) return kPercentRangeInvalid;
    for (final t in [i.minOrder.trim(), i.maxDisc.trim()]) {
      if (t.isNotEmpty && ((num.tryParse(t) ?? 0) <= 0)) return kDiscountLimitsInvalid;
    }
    final s = state.starts, e = state.ends;
    if (s != null && e != null && !e.isAfter(s)) return kEndAfterStart;
    if (state.rid != null && !state.wholeMenu && state.chosen.isEmpty) return kDiscountProductsRequired;
    final bgErr = BadgeStyleControls.colorError(i.bgHex, kBadgeColor);
    if (bgErr != null) return bgErr;
    final fgErr = BadgeStyleControls.colorError(i.fgHex, kTextColor);
    if (fgErr != null) return fgErr;
    return null;
  }

  /// جسم الخصم اللى بيتبعت للسيرفر (من غير restaurant_id؛ بيتضاف بره للجديد بس).
  Map<String, dynamic> body(DiscountFormInputs i) {
    num? n(String t) => t.trim().isEmpty ? null : num.tryParse(t.trim());
    return {
      'title': i.title.trim(),
      'discount_type': state.type,
      'discount_value': num.parse(i.value.trim()),
      'menu_item_ids': (state.rid == null || state.wholeMenu) ? null : state.chosen.join(','),
      'label_ar': i.labelAr.trim(),
      'label_en': i.labelEn.trim(),
      'badge_color': BadgeStyleControls.finalBg(i.bgHex, state.bgOpacity, '#CFFF04'),
      'badge_text_color': BadgeStyleControls.finalFg(i.fgHex)?.toUpperCase(),
      'starts_at': state.starts?.toUtc().toIso8601String(),
      'ends_at': state.ends?.toUtc().toIso8601String(),
      'is_active': state.active,
      'funded_by': state.fundedBy,
      'min_order_amount': n(i.minOrder),
      'max_discount_amount': n(i.maxDisc),
    };
  }
}
