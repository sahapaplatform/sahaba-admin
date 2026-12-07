import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api.dart';

// ===================== ساعات العمل =====================
// كل حالة حوار ساعات العمل فى HoursState: الأيام السبعة، "مفتوح ٢٤ ساعة"،
// وزرار الحفظ. اختيار الوقت نفسه (showTimePicker) بيفضل فى الشاشة،
// والكيوبت بيستقبل القيمة بس، والحفظ والنداء للسيرفر هنا.

/// بيقرا "HH:mm" من السيرفر؛ أى نص مش صالح بيرجع القيمة الافتراضية.
TimeOfDay parseClock(dynamic v, TimeOfDay d) {
  final p = '${v ?? ''}'.split(':');
  if (p.length < 2) return d;
  return TimeOfDay(
    hour: int.tryParse(p[0]) ?? d.hour,
    minute: int.tryParse(p[1]) ?? d.minute,
  );
}

/// "HH:mm" بالشكل اللى السيرفر بيستقبله.
String formatClock(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class HoursState extends Equatable {
  const HoursState({
    required this.closed,
    required this.open,
    required this.close,
    required this.always,
    this.busy = false,
  });

  /// 0 = الأحد … 6 = السبت، نفس ترتيب يوم الأسبوع فى قاعدة البيانات.
  final List<bool> closed;
  final List<TimeOfDay> open;
  final List<TimeOfDay> close;

  /// "مفتوح ٢٤ ساعة": بيصفّر الأيام كلها على 00:00–23:59.
  final bool always;
  final bool busy;

  factory HoursState.fromRows(List<Map<String, dynamic>> hours) {
    final closed = List<bool>.filled(7, false);
    final open = List<TimeOfDay>.filled(
      7,
      const TimeOfDay(hour: 10, minute: 0),
    );
    final close = List<TimeOfDay>.filled(
      7,
      const TimeOfDay(hour: 23, minute: 59),
    );
    for (final h in hours) {
      final d = h['day_of_week'] as int;
      closed[d] = h['is_closed'] == true;
      open[d] = parseClock(h['opens_at'], open[d]);
      close[d] = parseClock(h['closes_at'], close[d]);
    }
    return HoursState(
      closed: closed,
      open: open,
      close: close,
      always: hours.isEmpty,
    );
  }

  HoursState copyWith({
    List<bool>? closed,
    List<TimeOfDay>? open,
    List<TimeOfDay>? close,
    bool? always,
    bool? busy,
  }) => HoursState(
    closed: closed ?? this.closed,
    open: open ?? this.open,
    close: close ?? this.close,
    always: always ?? this.always,
    busy: busy ?? this.busy,
  );

  /// الصفوف اللى بتتبعت للسيرفر — نفس الشكل اللى كان بيتحسب فى الشاشة.
  List<Map<String, dynamic>> toRows() => [
    for (var d = 0; d < 7; d++)
      {
        'day_of_week': d,
        'is_closed': always ? false : closed[d],
        'opens_at': always
            ? '00:00'
            : (closed[d] ? null : formatClock(open[d])),
        'closes_at': always
            ? '23:59'
            : (closed[d] ? null : formatClock(close[d])),
      },
  ];

  @override
  List<Object?> get props => [always, busy, ...closed, ...open, ...close];
}

class HoursCubit extends Cubit<HoursState> {
  HoursCubit(this.restaurantId, List<Map<String, dynamic>> hours)
    : super(HoursState.fromRows(hours));

  final String restaurantId;

  void setAlways(bool v) => emit(state.copyWith(always: v));

  /// v = "اليوم مفتوح" من السويتش، فالمخزّن هو العكس.
  void setDayOpen(int day, bool v) =>
      emit(state.copyWith(closed: _at(state.closed, day, !v)));

  void setOpen(int day, TimeOfDay t) =>
      emit(state.copyWith(open: _at(state.open, day, t)));

  void setClose(int day, TimeOfDay t) =>
      emit(state.copyWith(close: _at(state.close, day, t)));

  /// نسخ يوم الأحد على الأيام كلها (زرار "انسخ الأحد للكل").
  void copySundayToAll() => emit(
    state.copyWith(
      closed: List<bool>.filled(7, state.closed[0]),
      open: List<TimeOfDay>.filled(7, state.open[0]),
      close: List<TimeOfDay>.filled(7, state.close[0]),
    ),
  );

  /// بيرجع true لو اتحفظ. الشاشة هى اللى بتعرض الرسالة وتقفل الحوار،
  /// ولو فشل بيرجع يرمى الاستثناء زى الأول عشان نفس رسالة الخطأ تظهر.
  Future<bool> save() async {
    emit(state.copyWith(busy: true));
    try {
      await Api.i.putHours(restaurantId, state.toRows());
      return true;
    } catch (_) {
      emit(state.copyWith(busy: false));
      rethrow;
    }
  }
}

List<T> _at<T>(List<T> src, int i, T v) {
  final out = List<T>.of(src);
  out[i] = v;
  return out;
}
