import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/ads_requests_repo.dart';

/// حالة طلبات الإعلانات: القايمة (Future للـLoader) والطلب اللى عليه شغل دلوقتى.
class AdsRequestsState extends Equatable {
  const AdsRequestsState({this.requests, this.busyId});

  final Future<List<Map<String, dynamic>>>? requests;
  final String? busyId;

  AdsRequestsState copyWith({
    Future<List<Map<String, dynamic>>>? requests,
    String? busyId,
    bool clearBusy = false,
  }) => AdsRequestsState(
    requests: requests ?? this.requests,
    busyId: clearBusy ? null : (busyId ?? this.busyId),
  );

  @override
  List<Object?> get props => [requests, busyId];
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
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(clearBusy: true));
    }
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
