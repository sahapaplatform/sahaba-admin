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

  /// آخر اشتراكات وصلت من السيرفر. بتتحفظ هنا عشان تتحقن في أي emit،
  /// مش تتوه لو وصلت قبل الـbundle (اللي بقى بياخد وقت أطول منها).
  List<Map<String, dynamic>>? _subs;

  /// تحميل القائمة. بيرجع الـfuture عشان السحب للتحديث يستنى البيانات الجديدة.
  Future<RestaurantsData> load({bool clearCache = false}) {
    if (clearCache) Api.i.clearCache();
    final f = _loadWithRetry();
    emit(state.copyWith(future: f));
    // الاشتراكات بقت طلب مستقل بعد ما الشاشة ترسم: عمود الاشتراك يتملى لما يوصل،
    // ومابنحبسش أول رسم القايمة على نداء تاني.
    Api.i
        .list('subscriptions',
            timeout: NetworkLimits.critical,
            attempts: NetworkLimits.criticalAttempts)
        .then((s) {
          _subs = (s as List).cast<Map<String, dynamic>>();
          if (isClosed) return;
          final cur = state.data;
          // الـbundle لسه ماجاش: الاشتراكات محفوظة في الحقل وهتتحقن مع الإmit بتاعه.
          if (cur == null) return;
          emit(state.copyWith(
            data: cur.copyWith(subs: _subs),
          ));
        })
        .catchError((Object e) {
          debugPrint('subscriptions load failed: $e');
        });
    f
        .then((d) {
          if (isClosed) return;
          // الاشتراكات لو كانت وصلت قبل الـbundle بتتحقن هنا بدل ما تتمسح.
          final subs = _subs;
          emit(state.copyWith(
              data: subs == null ? d : d.copyWith(subs: subs)));
        })
        // الشاشة بتستقبل نفس الـfuture، ففرع الخطأ بتاع الـLoader هو اللي بيعرض
        // «فشل التحميل» + إعادة المحاولة. السطر ده بس بيمنع الخطأ إنه يفضل
        // unhandled، وبيطبع السبب بدل ما يتبلع في صمت.
        .catchError((Object e) {
          debugPrint('restaurants load failed: $e');
        });
    return f;
  }

  /// محاولة تانية تلقائية قبل ما الشاشة تعرض فشل: الفشل هنا غالبًا تعليق
  /// شبكة لحظي (طلب واحد بيسيب الشاشة ١٥ ثانية)، والمحاولة التانية بتمشي.
  Future<RestaurantsData> _loadWithRetry() async {
    try {
      return await _fetch();
    } catch (_) {
      return _fetch();
    }
  }

  Future<RestaurantsData> _fetch() async {
    // المرجعيات (خطط/محافظات/مناطق/أنواع متاجر/تصنيفات) بقت تطلب لوحدها وبتتخزن
    // في كاش api.dart عشر دقايق، فكل فتحة للشاشة بتطلب اللي بيتغير بس: المتاجر
    // وعدد الأصناف. الـbundle القديم كان بيطلب ٨ قوايم في كل فتحة (~٣ ثواني)،
    // والاشتراكات بقت طلب مستقل زي ما كانت.
    const t = NetworkLimits.critical;
    const a = NetworkLimits.criticalAttempts;
    // القوايم المرجعية مش قاتلة: لو واحدة علّقت، القايمة تترسم عادي والقسم
    // اللي مش محمّل يبان في شريط «قسم مش محمّل» بدل ما الشاشة كلها تفشل.
    // مهلتها أقصر (٨ ثواني) ومحاولتين، والـbundle بس هو اللي عليه ١٥ ثانية.
    const tr = Duration(seconds: 8);
    const ar = 2;
    final missingRefs = <String>{};
    final got = <String, dynamic>{};
    Future<void> ref(String res) async {
      try {
        got[res] = await Api.i.get(res, timeout: tr, attempts: ar);
      } catch (_) {
        missingRefs.add(res);
        got[res] = <String, dynamic>{};
      }
    }

    // الـbundle مع أول ٣ قوايم = ٤ نداءات في نفس الوقت، وبعدين الدفعة التانية.
    // السقف في api.dart هو ٤ والپول في السيرفر ٨؛ الـ٩ المتوازية كانت بتعلّق
    // نداءات لحد ما الـinvocation يموت.
    final bundleF = Api.i.get(
      'bundle',
      query: {'names': 'restaurants,items-count'},
      timeout: t,
      attempts: a,
    );
    final refsF = Future.wait(['plans', 'governorates', 'areas'].map(ref)).then(
        (_) => Future.wait([
              'store-types',
              'food-categories',
              'restaurant-food-categories'
            ].map(ref)));
    final b = await bundleF as Map;
    await refsF;
    // `__errors`: السيرفر بيقول إن القسم ده فشل تحميله. بنعرضه كـ«قسم مش محمّل»
    // بدل ما نعتبر القايمة فاضية — الفاضي معناها مفيش بيانات، مش إن النداء فشل.
    final failed = <String>{
      if (b['__errors'] is Map) ...(b['__errors'] as Map).keys.map((e) => '$e'),
      ...missingRefs,
    };
    /// بتقبل رد الـbundle (`{items: [...]}` أو `{الاسم: [...]}`) ورد الـendpoint
    /// المستقل (`{الاسم: {items: [...]}}` أو `{الاسم: [...]}`).
    List<Map<String, dynamic>> pick(dynamic v, String k, {bool must = true}) {
      if (v == null) {
        if (must) throw ApiException('network', 0);
        return <Map<String, dynamic>>[];
      }
      var m = v is Map ? v : <String, dynamic>{k: v};
      if (m['items'] == null && m[k] is Map) m = m[k] as Map;
      final list =
          (m['items'] ?? m[k] ?? m['links'] ?? m['governorates'] ?? const [])
              as List;
      return list.cast<Map<String, dynamic>>();
    }

    final counts = ((b['items-count'] as Map?)?['counts'] as Map?) ?? const {};
    return RestaurantsData(
      failed.contains('restaurants')
          ? const <Map<String, dynamic>>[]
          : pick(b['restaurants'], 'restaurants'),
      const <Map<String, dynamic>>[],
      pick(got['plans'], 'plans'),
      pick(got['governorates'], 'governorates'),
      pick(got['areas'], 'areas'),
      itemCount: {
        for (final e in counts.entries) '${e.key}': (e.value as num).toInt(),
      },
      foodCats: RestaurantsData.buildFoodCats(
        pick(got['food-categories'], 'food-categories', must: false),
        pick(got['restaurant-food-categories'], 'restaurant-food-categories',
            must: false),
      ),
      storeTypes: pick(got['store-types'], 'store-types', must: false),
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

  /// إصدار أكواد لمتجر ناقصه كود (صف 819b).
  Future<Map<String, dynamic>> issueCodes(String id) => Api.i.issueStoreCodes(id);

  Future<List<Map<String, dynamic>>> hours(String id) => Api.i.getHours(id);
}
