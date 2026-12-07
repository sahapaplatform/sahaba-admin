import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/discounts_repo.dart';

class DiscountsState extends Equatable {
  const DiscountsState({
    required this.future,
    this.restaurants = const [],
    this.rid,
    this.query = '',
  });

  final Future<List<Map<String, dynamic>>> future;
  final List<Map<String, dynamic>> restaurants;

  /// فلتر المتجر (null = كل المتاجر).
  final String? rid;
  final String query;

  DiscountsState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    List<Map<String, dynamic>>? restaurants,
    String? rid,
    bool clearRid = false,
    String? query,
  }) =>
      DiscountsState(
        future: future ?? this.future,
        restaurants: restaurants ?? this.restaurants,
        rid: clearRid ? null : (rid ?? this.rid),
        query: query ?? this.query,
      );

  @override
  List<Object?> get props => [future, restaurants, rid, query];
}

/// منطق الخصومات: تحميل القائمة، الفلاتر، الحفظ/الحذف/التشغيل.
/// الويدجت بيرسم DiscountsState بس.
class DiscountsCubit extends Cubit<DiscountsState> {
  DiscountsCubit({DiscountsRepo? repo})
      : _repo = repo ?? const ApiDiscountsRepo(),
        super(DiscountsState(future: Future<List<Map<String, dynamic>>>.value(const []))) {
    _repo.restaurants().then((r) {
      if (!isClosed) emit(state.copyWith(restaurants: r));
    }).catchError((e) {
      if (!isClosed) emit(state.copyWith(restaurants: const []));
    });
    load();
  }

  final DiscountsRepo _repo;

  /// حوار الخصم بياخد نفس المستودع (وبالتالى نفس الـfake فى الاختبارات).
  DiscountsRepo get repo => _repo;

  // القائمة بتحمّل الكل دايمًا (خصم لكل المتاجر مالوش متجر)، والفلترة هنا.
  void load() => emit(state.copyWith(future: _repo.list()));

  Future<void> reload() async {
    _repo.clearCache();
    load();
    try {
      await state.future;
    } catch (_) {}
  }

  void setRestaurant(String? v) => emit(state.copyWith(rid: v, clearRid: v == null));

  void setQuery(String v) => emit(state.copyWith(query: v));

  /// [id] فاضي = خصم جديد. بيرجع (رسالة، هل هى خطأ؟) أو null لو اتلغى.
  Future<(String, bool)?> save({String? id, required Map<String, dynamic> body}) async {
    try {
      if (id == null) {
        await _repo.create(body);
      } else {
        await _repo.update(id, body);
      }
      _repo.clearCache();
      load();
      return (kSaved, false);
    } catch (e) {
      return (errText(e), true);
    }
  }

  Future<(String, bool)?> toggleActive(String id, bool v) async {
    try {
      await _repo.update(id, {'is_active': v});
      _repo.clearCache();
      load();
      return null;
    } catch (e) {
      return (errText(e), true);
    }
  }

  Future<(String, bool)?> remove(String id) async {
    try {
      await _repo.remove(id);
      _repo.clearCache();
      load();
      return (kDeleted, false);
    } catch (e) {
      return (errText(e), true);
    }
  }

  /// منتجات متجر معيّن (بتتحمّل لما المستخدم يفتح «منتجات مختارة»).
  Future<List<Map<String, dynamic>>> items(String restaurantId) => _repo.items(restaurantId);
}
