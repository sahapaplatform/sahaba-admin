import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/domain/ads_requests_repo.dart';

/// عدّادات القايمة الجانبية: عدد طلبات الإعلانات المستنية موافقة.
/// لو الطلب فشل العدّاد بيفضل على آخر قيمة معروفة — مش بيصفّر نفسه ويوهم
/// الأدمن إن مفيش حاجة مستنية.
class NavCountsState extends Equatable {
  const NavCountsState({this.pendingAds = 0, this.newOnes = 0});

  final int pendingAds;

  /// كام طلب جديد وصل من آخر مرة الأدمن شاف فيها — بيتصفّر لما يتأكّد.
  final int newOnes;

  NavCountsState copyWith({int? pendingAds, int? newOnes}) => NavCountsState(
    pendingAds: pendingAds ?? this.pendingAds,
    newOnes: newOnes ?? this.newOnes,
  );

  @override
  List<Object?> get props => [pendingAds, newOnes];
}

/// بيراقب طلبات الإعلانات: بيحمّل العدد أول ما اللوحة تفتح، وبعدها كل
/// [pollEvery] (لو اتبعت) عشان ينبّه الأدمن من غير ما يفتح التبويب بنفسه.
class NavCountsCubit extends Cubit<NavCountsState> {
  final AdsRequestsRepo _repo;
  final Duration? pollEvery;
  Timer? _timer;
  bool _loaded = false;

  NavCountsCubit({AdsRequestsRepo? repo, this.pollEvery, bool deferFirstLoad = false})
    : _repo = repo ?? const ApiAdsRequestsRepo(),
      super(const NavCountsState()) {
    // العدّاد مابيحبسش أول رسم: نداء `ads/campaigns` ده كان بياخد ~٢.٥ ثانية
    // جوه مسار فتح اللوحة، فبنشغّله بعد أول إطار. الـpolling بعد كده زي ما هو.
    // الافتراضي (deferFirstLoad=false) بيفضل يحمّل فورًا عشان الاختبارات والاستخدام
    // المباشر؛ الشِل هو اللي بيطلب التأجيل.
    if (deferFirstLoad) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!isClosed) load();
      });
    } else {
      load();
    }
    final every = pollEvery;
    if (every != null) {
      _timer = Timer.periodic(every, (_) => load());
    }
  }

  Future<void> load() async {
    try {
      final l = await _repo.pending();
      if (isClosed) return;
      final n = l.length;
      final grew = _loaded && n > state.pendingAds;
      _loaded = true;
      emit(
        state.copyWith(
          pendingAds: n,
          newOnes: grew ? n - state.pendingAds : state.newOnes,
        ),
      );
    } catch (_) {
      // سايبين آخر رقم معروف زى ما هو.
    }
  }

  /// الأدمن شاف التنبيه — مفيش داعى يتكرر.
  void acknowledge() {
    if (state.newOnes != 0) emit(state.copyWith(newOnes: 0));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
