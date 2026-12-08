import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/api.dart';
import '../../../core/widgets/store_search.dart';
import '../domain/restaurants_data.dart';

// ===================== المتاجر =====================
// كل حالة شاشة المتاجر فى RestaurantsState: البيانات المحمّلة، الفلاتر
// (المحذوفة/الحالة/التصنيف/البحث)، عدد الصفوف المعروضة، وحالة التحميل.
// كل نداءات السيرفر (تحميل/أرشفة/استرجاع/حذف/أكواد/مواعيد) هنا، والشاشة
// بترسم وبتفتح الحوارات بس.

/// نتيجة الفلترة: الصفوف المعروضة + العدّادات اللى الشاشة بتعرضها.
class RestaurantsView {
  const RestaurantsView({
    required this.rows,
    required this.total,
    required this.archivedCount,
  });
  final List<Map<String, dynamic>> rows;
  final int total;
  final int archivedCount;
}

class RestaurantsState extends Equatable {
  const RestaurantsState({
    this.future,
    this.data,
    this.showArchived = false,
    this.typeFilter,
    this.q = '',
    this.status = 'all',
    this.limit = 20,
  });

  final Future<RestaurantsData>? future;
  final RestaurantsData? data;
  final bool showArchived;
  final String? typeFilter;
  final String q;
  final String status;
  final int limit;

  RestaurantsState copyWith({
    Future<RestaurantsData>? future,
    RestaurantsData? data,
    bool? showArchived,
    String? typeFilter,
    bool clearTypeFilter = false,
    String? q,
    String? status,
    int? limit,
  }) => RestaurantsState(
    future: future ?? this.future,
    data: data ?? this.data,
    showArchived: showArchived ?? this.showArchived,
    typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
    q: q ?? this.q,
    status: status ?? this.status,
    limit: limit ?? this.limit,
  );

  @override
  List<Object?> get props => [
    future,
    data,
    showArchived,
    typeFilter,
    q,
    status,
    limit,
  ];
}

class RestaurantsCubit extends Cubit<RestaurantsState> {
  RestaurantsCubit() : super(const RestaurantsState()) {
    load();
  }

  /// تحميل القائمة. بيرجع الـfuture عشان السحب للتحديث يستنى البيانات الجديدة.
  Future<RestaurantsData> load({bool clearCache = false}) {
    if (clearCache) Api.i.clearCache();
    final f = _fetch();
    emit(state.copyWith(future: f));
    f
        .then((d) {
          if (!isClosed) emit(state.copyWith(data: d));
        })
        // الشاشة بتستقبل نفس الـfuture، ففرع الخطأ بتاع الـLoader هو اللي بيعرض
        // «فشل التحميل» + إعادة المحاولة. السطر ده بس بيمنع الخطأ إنه يفضل
        // unhandled، وبيطبع السبب بدل ما يتبلع في صمت.
        .catchError((Object e) {
          debugPrint('restaurants load failed: $e');
        });
    return f;
  }

  Future<RestaurantsData> _fetch() async {
    // الـbundle فيه اللي الشاشة محتاجاه عشان ترسم، والاشتراكات بقت طلب لوحدها (مجموعة مستقلة)
    // عشان تتحمّل عند الحاجة بدل ما تتسحب مع كل فتحة للشاشة.
    final res = await Future.wait([
      // مهلة قصيرة ومحاولة واحدة: دي شاشة أولى والناس واقفة قدامها. الافتراضي
      // (45 ثانية × محاولتين) كان بيخلي السبينر يقعد لحد ~90 ثانية قبل ما تبان
      // رسالة الفشل، واللي بيشوفها بيفتكر اللوحة واقفة.
      Api.i.get(
        'bundle',
        query: {
          'names': 'governorates,restaurants,plans,areas,items-count,food-categories,restaurant-food-categories,store-types',
        },
        timeout: NetworkLimits.critical,
        attempts: NetworkLimits.criticalAttempts,
      ),
      Api.i.list('subscriptions',
          timeout: NetworkLimits.critical, attempts: NetworkLimits.criticalAttempts),
    ]);
    final b = res[0] as Map;
    final subs = (res[1] as List).cast<Map<String, dynamic>>();
    // `__errors`: السيرفر بيقول إن القسم ده فشل تحميله. بنعرضه كـ«قسم مش محمّل»
    // بدل ما نعتبر القايمة فاضية — الفاضي معناها مفيش بيانات، مش إن النداء فشل.
    final failed = <String>{
      if (b['__errors'] is Map) ...(b['__errors'] as Map).keys.map((e) => '$e'),
    };
    List<Map<String, dynamic>> l(String k, {bool must = true}) {
      if (failed.contains(k)) return <Map<String, dynamic>>[];
      final v = b[k];
      if (v == null) {
        if (must) throw ApiException('network', 0);
        return <Map<String, dynamic>>[];
      }
      final m = v as Map;
      final list =
          (m['items'] ?? m[k] ?? m['links'] ?? m['governorates'] ?? const [])
              as List;
      return list.cast<Map<String, dynamic>>();
    }

    final counts = ((b['items-count'] as Map?)?['counts'] as Map?) ?? const {};
    return RestaurantsData(
      l('restaurants'),
      subs,
      l('plans'),
      l('governorates'),
      l('areas'),
      itemCount: {
        for (final e in counts.entries) '${e.key}': (e.value as num).toInt(),
      },
      foodCats: RestaurantsData.buildFoodCats(
        l('food-categories', must: false),
        l('restaurant-food-categories', must: false),
      ),
      storeTypes: l('store-types', must: false),
      missing: failed.toList()..sort(),
    );
  }

  void setQuery(String v) => emit(state.copyWith(q: v, limit: 20));

  void setStatus(String v) => emit(state.copyWith(status: v, limit: 20));

  void setType(String? v) => emit(
    v == null
        ? state.copyWith(clearTypeFilter: true)
        : state.copyWith(typeFilter: v),
  );

  void setArchived(bool v) => emit(state.copyWith(showArchived: v));

  void showMore() => emit(state.copyWith(limit: state.limit + 20));

  /// الفلترة اللى كانت فى build الشاشة: نفس الترتيب ونفس شروط الاشتراك.
  RestaurantsView view() {
    final d = state.data;
    if (d == null) {
      return const RestaurantsView(rows: [], total: 0, archivedCount: 0);
    }
    var rows = d.restaurants
        .where(
          (r) => state.showArchived
              ? r['archived_at'] != null
              : r['archived_at'] == null,
        )
        .toList();
    if (state.typeFilter != null) {
      rows = rows
          .where((r) => '${r['store_type_id'] ?? ''}' == state.typeFilter)
          .toList();
    }
    if (state.q.trim().isNotEmpty) {
      rows = rows.where((r) => storeMatches(r, state.q)).toList();
    }
    if (state.status != 'all') {
      rows = rows.where((r) {
        final sub = d.subOf(r['id'] as String);
        final e = sub == null ? null : DateTime.tryParse('${sub['ends_at']}');
        final exp = e == null || e.isBefore(DateTime.now());
        if (state.status == 'expired') return exp;
        if (state.status == 'closed') return r['customer_open'] != true;
        return r['customer_open'] == true;
      }).toList();
    }
    final total = rows.length;
    if (rows.length > state.limit) rows = rows.take(state.limit).toList();
    final archivedCount = d.restaurants
        .where((r) => r['archived_at'] != null)
        .length;
    return RestaurantsView(
      rows: rows,
      total: total,
      archivedCount: archivedCount,
    );
  }

  Future<void> archive(String id) => Api.i.post('restaurants/$id/archive', {});

  Future<void> restore(String id) => Api.i.post('restaurants/$id/restore', {});

  Future<void> hardDelete(String id) => Api.i.remove('restaurants', id);

  Future<String> rotateReceptionCode(String id) =>
      Api.i.rotateReceptionCode(id);

  Future<String> rotateMerchantCode(String id) => Api.i.rotateMerchantCode(id);

  Future<List<Map<String, dynamic>>> hours(String id) => Api.i.getHours(id);
}
