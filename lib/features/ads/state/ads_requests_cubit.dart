import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/ads_requests_repo.dart';

/// حالة طلبات الإعلانات: القايمة (Future للـLoader) والطلب اللى عليه شغل دلوقتى.
class AdsRequestsState extends Equatable {
  const AdsRequestsState({this.requests, this.busyId, this.query = ''});

  final Future<List<Map<String, dynamic>>>? requests;
  final String? busyId;

  /// بحث الأدمن: اسم المتجر أو رقمه (substring، مش حساس لحالة الحروف).
  final String query;

  AdsRequestsState copyWith({
    Future<List<Map<String, dynamic>>>? requests,
    String? busyId,
    String? query,
    bool clearBusy = false,
  }) => AdsRequestsState(
    requests: requests ?? this.requests,
    busyId: clearBusy ? null : (busyId ?? this.busyId),
    query: query ?? this.query,
  );

  /// الطلبات بعد البحث — الفرز/الفلترة هنا مش فى الويدجت.
  List<Map<String, dynamic>> filter(List<Map<String, dynamic>> all) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((c) {
      final name = '${c['restaurant_name'] ?? ''}'.toLowerCase();
      final id = '${c['restaurant_id'] ?? ''}'.toLowerCase();
      return name.contains(q) || id.contains(q);
    }).toList();
  }

  @override
  List<Object?> get props => [requests, busyId, query];
}

/// منطق طلبات الإعلانات: تحميل، موافقة (تحصيل)، ورفض.
/// كل إجراء بيرجّع (رسالة، isError)؛ null لو فيه إجراء شغال بالفعل.
class AdsRequestsCubit extends Cubit<AdsRequestsState> {
  final AdsRequestsRepo _repo;

  AdsRequestsCubit({AdsRequestsRepo? repo})
    : _repo = repo ?? const ApiAdsRequestsRepo(),
      super(const AdsRequestsState()) {
    load();
  }

  void load() => emit(state.copyWith(requests: _repo.pending()));

  /// بحث الأدمن فى القايمة (اسم المتجر أو رقمه) — من غير نداء سيرفر جديد.
  void setQuery(String q) => emit(state.copyWith(query: q));

  Future<(String, bool)?> _run(
    String id,
    Future<void> Function() fn,
    String done,
  ) async {
    if (state.busyId != null) return null;
    emit(state.copyWith(busyId: id));
    try {
      await fn();
      if (!isClosed) load();
      return (done, false);
    } catch (e) {
      // مفيش أى تحديث محلى للحالة عند الفشل: الرسالة بتيجى من السيرفر
      // والقايمة بتترجع زى ما هى لحد ما الطلب يتنفّذ فعلاً.
      return (_errAr(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(clearBusy: true));
    }
  }

  /// أخطاء الرفض المعروفة من السيرفر: 409 CAMPAIGN_NOT_PENDING و404 CAMPAIGN_NOT_FOUND.
  String _errAr(Object e) {
    if (e is ApiException) {
      if (e.code == 'CAMPAIGN_NOT_PENDING') return kAdsRequestNotPending;
      if (e.code == 'CAMPAIGN_NOT_FOUND') return kAdsRequestGone;
    }
    return errText(e);
  }

  /// الموافقة = تأكيد التحصيل: المبلغ والمرجع إجبارى على السيرفر.
  Future<(String, bool)?> approve(
    Map<String, dynamic> c, {
    required num amount,
    required String ref,
    String? paidOn,
  }) => _run(
    '${c['id']}',
    () => _repo.approve(
      campaignId: '${c['id']}',
      amount: amount,
      ref: ref,
      paidOn: paidOn,
    ),
    kAdsRequestApproved,
  );

  Future<(String, bool)?> reject(
    Map<String, dynamic> c, {
    String reason = '',
  }) => _run(
    '${c['id']}',
    () => _repo.reject(campaignId: '${c['id']}', reason: reason),
    kAdsRequestRejected,
  );
}
