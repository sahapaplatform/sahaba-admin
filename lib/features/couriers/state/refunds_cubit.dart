import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/core.dart';
import '../domain/refunds_repo.dart';

class RefundsState extends Equatable {
  const RefundsState({
    required this.future,
    this.busy = false,
    this.older = const [],
    this.hasMore = false,
    this.loadingMore = false,
    this.moreError = false,
  });

  final Future<List<Map<String, dynamic>>> future;
  final bool busy;

  /// الصفحات الأقدم اللى اتجابت بـ«حمّل الأقدم»، بتترسم تحت الصفحة الأولى.
  final List<Map<String, dynamic>> older;

  /// فيه أقدم من اللى معروض؟ (من `next_cursor`).
  final bool hasMore;

  /// صفحة أقدم بتتحمّل دلوقتى.
  final bool loadingMore;

  /// آخر محاولة لتحميل الأقدم فشلت.
  final bool moreError;

  RefundsState copyWith({
    Future<List<Map<String, dynamic>>>? future,
    bool? busy,
    List<Map<String, dynamic>>? older,
    bool? hasMore,
    bool? loadingMore,
    bool? moreError,
  }) => RefundsState(
    future: future ?? this.future,
    busy: busy ?? this.busy,
    older: older ?? this.older,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    moreError: moreError ?? this.moreError,
  );

  @override
  List<Object?> get props => [future, busy, older, hasMore, loadingMore, moreError];
}

/// منطق الاستردادات: تحميل القائمة (بصفحات) وإعادة محاولة الاسترداد اللى فشل.
/// الشاشة بترسم RefundsState بس.
class RefundsCubit extends Cubit<RefundsState> {
  RefundsCubit({RefundsRepo? repo})
    : _repo = repo ?? const ApiRefundsRepo(),
      super(
        RefundsState(
          future: Future<List<Map<String, dynamic>>>.value(const []),
        ),
      ) {
    load();
  }

  final RefundsRepo _repo;

  /// مؤشر الصفحة اللي بعدها من `next_cursor` (`<created_at>|<id>`).
  String? _cursor;

  Future<List<Map<String, dynamic>>> _fetchFirstPage() async {
    final p = await _repo.page();
    _cursor = p.nextCursor;
    if (!isClosed) emit(state.copyWith(hasMore: p.nextCursor != null));
    return p.rows;
  }

  void load() {
    _cursor = null;
    emit(
      state.copyWith(
        future: _fetchFirstPage(),
        older: const [],
        hasMore: false,
        loadingMore: false,
        moreError: false,
      ),
    );
  }

  /// «حمّل الأقدم»: صفحة تانية بـ`before`، بتتضاف تحت اللي ظاهر.
  Future<void> loadOlder() async {
    final c = _cursor;
    if (c == null || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true, moreError: false));
    try {
      final p = await _repo.page(before: c);
      if (isClosed) return;
      _cursor = p.nextCursor;
      emit(
        state.copyWith(
          older: [...state.older, ...p.rows],
          hasMore: p.nextCursor != null,
          loadingMore: false,
        ),
      );
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loadingMore: false, moreError: true));
    }
  }

  /// بيرجع (رسالة، هل هى خطأ؟) — الشاشة بتطلّعها toast.
  Future<(String, bool)?> retry(String id) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    try {
      await _repo.retry(id);
      _repo.clearCache();
      load();
      return (kRefundResent, false);
    } catch (e) {
      return (errText(e), true);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }
}
