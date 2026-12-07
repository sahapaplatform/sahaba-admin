import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/overview_repo.dart';

/// حالة شاشة «نظرة عامة»: البيانات المجمّعة (Future للـLoader).
class OverviewState extends Equatable {
  const OverviewState({this.data, this.failed = const []});

  final Future<Map<String, List<Map<String, dynamic>>>>? data;

  /// الأقسام اللى طلبها فشل — الشاشة بتعرض الباقى وبتقول اللى ناقص.
  final List<String> failed;

  OverviewState copyWith({Future<Map<String, List<Map<String, dynamic>>>>? data, List<String>? failed}) =>
      OverviewState(data: data ?? this.data, failed: failed ?? this.failed);

  @override
  List<Object?> get props => [data, failed];
}

/// منطق الشاشة: تحميل المتاجر والطلبات والاشتراكات والعدّادات مرة واحدة.
class OverviewCubit extends Cubit<OverviewState> {
  final OverviewRepo _repo;

  OverviewCubit({OverviewRepo? repo})
    : _repo = repo ?? const ApiOverviewRepo(),
      super(const OverviewState()) {
    load();
  }

  void load() {
    final failed = <String>[];
    final f = _build(failed);
    emit(OverviewState(data: f));
    // لما التحميل يخلص نعلن الأقسام اللى فشلت، والشاشة بتعرض الباقى.
    f.then((_) {
      if (!isClosed) emit(state.copyWith(failed: List.unmodifiable(failed)));
    }).catchError((_) {});
  }

  /// كل قسم بيتحمّل لوحده: طلب فاشل مبيرميش الطلبات الناجحة معاه.
  Future<Map<String, List<Map<String, dynamic>>>> _build(List<String> failed) async {
    Future<List<Map<String, dynamic>>> safe(
      Future<List<Map<String, dynamic>>> Function() f,
      String label,
    ) async {
      try {
        return await f();
      } catch (_) {
        failed.add(label);
        return const <Map<String, dynamic>>[];
      }
    }

    final results = await Future.wait([
      safe(_repo.restaurants, 'المتاجر'),
      safe(_repo.latestOrders, 'الطلبات'),
      safe(_repo.subscriptions, 'الاشتراكات'),
      () async {
        try {
          return [await _repo.counts()];
        } catch (_) {
          failed.add('العدّادات');
          return <Map<String, dynamic>>[<String, dynamic>{}];
        }
      }(),
    ]);
    return <String, List<Map<String, dynamic>>>{
      'restaurants': results[0],
      'orders': results[1],
      'subs': results[2],
      'counts': results[3],
    };
  }

  /// تحديث حقيقى: يمسح الكاش، يحمّل، ويستنى الداتا الجديدة (للـpull-to-refresh).
  Future<void> reload() async {
    _repo.clearCache();
    load();
    try {
      await state.data;
    } catch (_) {}
  }
}
