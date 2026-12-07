import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/domain/ads_requests_repo.dart';

/// عدّادات القايمة الجانبية: عدد طلبات الإعلانات المستنية موافقة.
/// لو الطلب فشل العدّاد بيفضل على آخر قيمة معروفة — مش بيصفّر نفسه ويوهم
/// الأدمن إن مفيش حاجة مستنية.
class NavCountsState extends Equatable {
  const NavCountsState({this.pendingAds = 0});

  final int pendingAds;

  NavCountsState copyWith({int? pendingAds}) =>
      NavCountsState(pendingAds: pendingAds ?? this.pendingAds);

  @override
  List<Object?> get props => [pendingAds];
}

class NavCountsCubit extends Cubit<NavCountsState> {
  final AdsRequestsRepo _repo;

  NavCountsCubit({AdsRequestsRepo? repo})
    : _repo = repo ?? const ApiAdsRequestsRepo(),
      super(const NavCountsState());

  Future<void> load() async {
    try {
      final l = await _repo.pending();
      if (!isClosed) emit(state.copyWith(pendingAds: l.length));
    } catch (_) {
      // سايبين آخر رقم معروف زى ما هو.
    }
  }
}
