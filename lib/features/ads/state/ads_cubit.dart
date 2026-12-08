import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/ads_repo.dart';

/// حالة شاشة الإعلانات: الحملات، الدفتر، الإعدادات، والمتاجر/التصنيفات.
class AdsState extends Equatable {
  const AdsState({
    this.campaigns,
    this.ledger,
    this.config,
    this.stores = const [],
    this.categories = const [],
    this.busy = false,
    this.statusFilter,
    this.query = '',
    this.ledgerOlder = const [],
    this.ledgerHasMore = false,
    this.ledgerLoadingMore = false,
    this.ledgerMoreError = false,
  });

  final Future<List<Map<String, dynamic>>>? campaigns;
  final Future<({List<Map<String, dynamic>> entries, num? balance})>? ledger;
  final Future<Map<String, dynamic>>? config;

  /// المتاجر والتصنيفات لحوار الحملة الجديدة.
  final List<Map<String, dynamic>> stores;
  final List<Map<String, dynamic>> categories;
  final bool busy;

  /// فلتر حالة الحملات فى التبويب: null = الكل.
  final String? statusFilter;

  /// نص البحث فوق قايمة الحملات: اسم المتجر أو رقمه أو تليفون صاحبه.
  final String query;

  /// الصفحات الأقدم اللي اتحمّلت بزر «حمّل الأقدم» فى تبويب الدفتر.
  final List<Map<String, dynamic>> ledgerOlder;
  final bool ledgerHasMore;
  final bool ledgerLoadingMore;
  final bool ledgerMoreError;

  AdsState copyWith({
    Future<List<Map<String, dynamic>>>? campaigns,
    Future<({List<Map<String, dynamic>> entries, num? balance})>? ledger,
    Future<Map<String, dynamic>>? config,
    List<Map<String, dynamic>>? stores,
    List<Map<String, dynamic>>? categories,
    bool? busy,
    String? statusFilter,
    String? query,
    bool clearFilter = false,
    List<Map<String, dynamic>>? ledgerOlder,
    bool? ledgerHasMore,
    bool? ledgerLoadingMore,
    bool? ledgerMoreError,
  }) => AdsState(
    campaigns: campaigns ?? this.campaigns,
    ledger: ledger ?? this.ledger,
    config: config ?? this.config,
    stores: stores ?? this.stores,
    categories: categories ?? this.categories,
    busy: busy ?? this.busy,
    statusFilter: clearFilter ? null : (statusFilter ?? this.statusFilter),
    query: query ?? this.query,
    ledgerOlder: ledgerOlder ?? this.ledgerOlder,
    ledgerHasMore: ledgerHasMore ?? this.ledgerHasMore,
    ledgerLoadingMore: ledgerLoadingMore ?? this.ledgerLoadingMore,
    ledgerMoreError: ledgerMoreError ?? this.ledgerMoreError,
  );

  @override
  List<Object?> get props => [
    campaigns,
    ledger,
    config,
    stores,
    categories,
    busy,
    statusFilter,
    query,
    ledgerOlder,
    ledgerHasMore,
    ledgerLoadingMore,
    ledgerMoreError,
  ];
}

/// منطق الإعلانات: تحميل التلات تابات، والمتاجر/التصنيفات، والكتابات
/// (حملة جديدة، تحصيل، استرداد). الشاشة بترسم AdsState بس.
class AdsCubit extends Cubit<AdsState> {
  final AdsRepo _repo;

  AdsCubit({AdsRepo? repo})
    : _repo = repo ?? const ApiAdsRepo(),
      super(const AdsState()) {
    _loadLookups();
    reload();
  }

  Future<void> _loadLookups() async {
    try {
      final s = await _repo.stores();
      final c = await _repo.categories();
      if (!isClosed) emit(state.copyWith(stores: s, categories: c));
    } catch (_) {
      // الحوار بيقول «بيحمّل المتاجر» لو لسه فاضية؛ مفيش داعى نزعّق هنا.
    }
  }

  /// فلتر حالة الحملات: بيحمّل القايمة بالحالة المطلوبة (null = الكل).
  void setFilter(String? status) => emit(
    state.copyWith(
      statusFilter: status,
      clearFilter: status == null,
      campaigns: _repo.campaigns(status: status),
    ),
  );

  /// نص البحث فوق قايمة الحملات. الفلترة بتحصل فى الشاشة على القايمة
  /// اللى محمّلة، فمفيش نداء جديد للسيرفر مع كل حرف.
  void setQuery(String v) => emit(state.copyWith(query: v));

  /// مؤشر الصفحة اللي بعدها من دفتر الإعلانات (`<created_at>|<id>`).
  String? _ledgerCursor;

  /// صفحة واحدة من الدفتر: الـAPI الحقيقي بيرجّع مؤشر الصفحة اللي بعدها،
  /// والـfakes القديمة بترجع القايمة كلها كصفحة واحدة (مفيش أقدم).
  Future<AdsLedgerPageData> _ledgerPage({String? before}) async {
    final r = _repo;
    if (r is AdsLedgerPager) return r.ledgerPage(before: before);
    final one = await _repo.ledger();
    return AdsLedgerPageData(one.entries, balance: one.balance);
  }

  Future<({List<Map<String, dynamic>> entries, num? balance})>
  _fetchLedgerPage() async {
    final p = await _ledgerPage();
    _ledgerCursor = p.nextCursor;
    if (!isClosed) emit(state.copyWith(ledgerHasMore: p.nextCursor != null));
    return (entries: p.entries, balance: p.balance);
  }

  /// بيعيد تحميل التلات تابات (الحملات/الدفتر/الإعدادات) — بعد أى كتابة.
  void reload() => emit(
    state.copyWith(
      campaigns: _repo.campaigns(status: state.statusFilter),
      ledger: _fetchLedgerPage(),
      config: _repo.config(),
      ledgerOlder: const [],
      ledgerHasMore: false,
      ledgerLoadingMore: false,
      ledgerMoreError: false,
    ),
  );

  /// «حمّل الأقدم» في الدفتر: صفحة تانية بـ`before`، بتتضاف تحت اللي ظاهر.
  Future<void> loadLedgerOlder() async {
    final c = _ledgerCursor;
    if (c == null || state.ledgerLoadingMore) return;
    emit(state.copyWith(ledgerLoadingMore: true, ledgerMoreError: false));
    try {
      final p = await _ledgerPage(before: c);
      if (isClosed) return;
      _ledgerCursor = p.nextCursor;
      emit(
        state.copyWith(
          ledgerOlder: [...state.ledgerOlder, ...p.entries],
          ledgerHasMore: p.nextCursor != null,
          ledgerLoadingMore: false,
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(ledgerLoadingMore: false, ledgerMoreError: true));
      }
    }
  }

  Future<(String?, bool)> _run(
    Future<void> Function() op, {
    String? done,
  }) async {
    emit(state.copyWith(busy: true));
    try {
      await op();
      reload();
      return (done, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }

  Future<(String?, bool)> createCampaign({
    required String restaurantId,
    required String? categoryId,
    required int days,
  }) => _run(
    () => _repo.createCampaign(
      restaurantId: restaurantId,
      categoryId: categoryId,
      days: days,
    ),
    done: kCampaignCreated,
  );

  Future<(String?, bool)> fund({
    required String campaignId,
    required num amount,
    required String ref,
    String? paidOn,
  }) => _run(
    () => _repo.fund(
      campaignId: campaignId,
      amount: amount,
      ref: ref,
      paidOn: paidOn,
    ),
    done: kCollectionLogged,
  );

  Future<(String?, bool)> refund({
    required String campaignId,
    required num amount,
    required String ref,
    required String reason,
  }) => _run(
    () => _repo.refund(
      campaignId: campaignId,
      amount: amount,
      ref: ref,
      reason: reason,
    ),
    done: kRefundLogged,
  );

  /// دفتر حملة واحدة (بيتفتح فى شيت سفلى) — قراءة بس، مش بتغيّر الحالة.
  Future<({List<Map<String, dynamic>> entries, num? balance})> campaignLedger(
    String campaignId,
  ) => _repo.ledger(campaignId: campaignId);
}
