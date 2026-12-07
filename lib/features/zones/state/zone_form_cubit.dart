import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/core.dart';
import '../domain/zones_repo.dart';

/// حالة فورم المنطقة: الكورنرز اللى اتضربت على الخريطة، مفتوحة/مقفولة، وانتظار الحفظ.
class ZoneFormState extends Equatable {
  const ZoneFormState({this.points = const [], this.open = true, this.busy = false});

  final List<LatLng> points;
  final bool open;
  final bool busy;

  /// الشكل بيتقفل لما يبقى فيه ٣ كورنرز على الأقل.
  bool get canClose => points.length >= 3;

  ZoneFormState copyWith({List<LatLng>? points, bool? open, bool? busy}) =>
      ZoneFormState(points: points ?? this.points, open: open ?? this.open, busy: busy ?? this.busy);

  @override
  List<Object?> get props => [points, open, busy];
}

/// منطق فورم المنطقة: الكورنرز، التراجع، والتحقق والحفظ.
class ZoneFormCubit extends Cubit<ZoneFormState> {
  /// null = منطقة جديدة.
  final String? zoneId;
  final ZonesRepo _repo;

  ZoneFormCubit({this.zoneId, Map<String, dynamic>? zone, ZonesRepo? repo})
    : _repo = repo ?? const ApiZonesRepo(),
      super(ZoneFormState(points: _parse(zone?['polygon']), open: zone?['is_open'] != false));

  static List<LatLng> _parse(Object? poly) {
    final pts = <LatLng>[];
    if (poly is List) {
      for (final p in poly) {
        if (p is List && p.length == 2 && p[0] is num && p[1] is num) {
          pts.add(LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble()));
        }
      }
    }
    return pts;
  }

  void addPoint(LatLng p) => emit(state.copyWith(points: [...state.points, p]));

  /// سحب كورنر موجود: بنستبدل النقطة فى مكانها من غير ما نغيّر ترتيب الشكل.
  void movePoint(int i, LatLng p) {
    if (i < 0 || i >= state.points.length) return;
    final next = [...state.points];
    next[i] = p;
    emit(state.copyWith(points: next));
  }

  void undo() {
    if (state.points.isEmpty) return;
    emit(state.copyWith(points: state.points.sublist(0, state.points.length - 1)));
  }

  void clear() {
    if (state.points.isEmpty) return;
    emit(state.copyWith(points: const []));
  }

  void setOpen(bool v) => emit(state.copyWith(open: v));

  /// المضلع بالترتيب اللى اتضرب بيه: [[lat, lng], ...] زى ما الـAPI مستنية.
  Map<String, dynamic> body(String name) => {
    'name_ar': name.trim(),
    'polygon': [
      for (final p in state.points) [p.latitude, p.longitude]
    ],
    'is_open': state.open,
  };

  /// بيرجّع null لو الحفظ شغال أصلاً، وغير كده (رسالة، فيه خطأ؟).
  Future<(String, bool)?> save(String name) async {
    if (state.busy) return null;
    if (name.trim().isEmpty) return (kZoneNameRequired, true);
    if (!state.canClose) return (kZoneNeed3, true);
    emit(state.copyWith(busy: true));
    try {
      await _repo.save(id: zoneId, body: body(name));
      _repo.clearCache();
      return (kSaved, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      if (!isClosed) emit(state.copyWith(busy: false));
    }
  }
}
