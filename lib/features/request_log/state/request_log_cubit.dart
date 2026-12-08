import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/request_log_repo.dart';

class RequestLogState extends Equatable {
  const RequestLogState({
    this.rows = const [],
    this.loading = true,
    this.loadingMore = false,
    this.error = false,
    this.hasMore = false,
    this.from,
    this.to,
    this.actorId,
    this.status,
    this.actors = const {},
  });

  final List<Map<String, dynamic>> rows;
  final bool loading;
  final bool loadingMore;
  final bool error;
  final bool hasMore;
  final DateTime? from;
  final DateTime? to;
  final String? actorId;
  final String? status;

  /// الفاعلين اللي ظهروا في الصفوف المحمّلة (actor_id ← إيميل) لقايمة الفلتر.
  final Map<String, String> actors;

  RequestLogState copyWith({
    List<Map<String, dynamic>>? rows,
    bool? loading,
    bool? loadingMore,
    bool? error,
    bool? hasMore,
    DateTime? from,
    DateTime? to,
    String? actorId,
    String? status,
    Map<String, String>? actors,
    bool clearFrom = false,
    bool clearTo = false,
    bool clearActor = false,
    bool clearStatus = false,
  }) =>
      RequestLogState(
        rows: rows ?? this.rows,
        loading: loading ?? this.loading,
        loadingMore: loadingMore ?? this.loadingMore,
        error: error ?? this.error,
        hasMore: hasMore ?? this.hasMore,
        from: clearFrom ? null : (from ?? this.from),
        to: clearTo ? null : (to ?? this.to),
        actorId: clearActor ? null : (actorId ?? this.actorId),
        status: clearStatus ? null : (status ?? this.status),
        actors: actors ?? this.actors,
      );

  @override
  List<Object?> get props => [rows, loading, loadingMore, error, hasMore, from, to, actorId, status, actors];
}

/// شاشة قراءة سجل طلبات الأدمن: فلتر تاريخ/فاعل/نتيجة وتحميل الأقدم.
class RequestLogCubit extends Cubit<RequestLogState> {
  RequestLogCubit({RequestLogRepo? repo})
      : _repo = repo ?? const ApiRequestLogRepo(),
        super(const RequestLogState()) {
    load();
  }

  final RequestLogRepo _repo;
  String? _cursor;
  int _gen = 0;

  Future<RequestLogPage> _fetch({String? before}) {
    final s = state;
    return _repo.page(
      // من أول اليوم لآخره بالتوقيت المحلي.
      from: s.from?.toUtc().toIso8601String(),
      to: s.to == null ? null : DateTime(s.to!.year, s.to!.month, s.to!.day, 23, 59, 59, 999).toUtc().toIso8601String(),
      actorId: s.actorId,
      status: s.status,
      before: before,
    );
  }

  Map<String, String> _actorsOf(List<Map<String, dynamic>> rows) {
    final m = {...state.actors};
    for (final r in rows) {
      final id = '${r['actor_id'] ?? ''}';
      if (id.isEmpty) continue;
      final mail = '${r['actor_email'] ?? ''}'.trim();
      m[id] = mail.isEmpty ? (m[id] ?? id) : mail;
    }
    return m;
  }

  Future<void> load() async {
    final g = ++_gen;
    _cursor = null;
    emit(state.copyWith(loading: true, error: false, rows: const [], hasMore: false));
    try {
      final p = await _fetch();
      if (isClosed || g != _gen) return;
      _cursor = p.nextCursor;
      emit(state.copyWith(
        rows: p.rows,
        loading: false,
        hasMore: p.hasMore && p.nextCursor != null,
        actors: _actorsOf(p.rows),
      ));
    } catch (_) {
      if (!isClosed && g == _gen) emit(state.copyWith(loading: false, error: true));
    }
  }

  Future<void> loadOlder() async {
    final c = _cursor;
    if (c == null || state.loadingMore) return;
    final g = _gen;
    emit(state.copyWith(loadingMore: true, error: false));
    try {
      final p = await _fetch(before: c);
      if (isClosed || g != _gen) return;
      _cursor = p.nextCursor;
      final all = [...state.rows, ...p.rows];
      emit(state.copyWith(
        rows: all,
        loadingMore: false,
        hasMore: p.hasMore && p.nextCursor != null,
        actors: _actorsOf(p.rows),
      ));
    } catch (_) {
      if (!isClosed && g == _gen) emit(state.copyWith(loadingMore: false, error: true));
    }
  }

  void setFrom(DateTime? d) {
    emit(state.copyWith(from: d, clearFrom: d == null));
    load();
  }

  void setTo(DateTime? d) {
    emit(state.copyWith(to: d, clearTo: d == null));
    load();
  }

  void setActor(String? id) {
    emit(state.copyWith(actorId: id, clearActor: id == null));
    load();
  }

  void setStatus(String? s) {
    emit(state.copyWith(status: s, clearStatus: s == null));
    load();
  }
}
