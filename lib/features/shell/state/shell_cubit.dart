import 'dart:async';
// ignore: deprecated_member_use
import 'dart:html' as html;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/routes.dart';

/// حالة الشل: الشاشة الحالية، رقم الجيل (بيتغيّر لما ننتقل عشان الشاشة تحمّل
/// داتا جديدة)، والأقسام المقفولة فى القايمة الجانبية.
class ShellState extends Equatable {
  const ShellState({
    required this.index,
    required this.gen,
    required this.collapsed,
  });

  final int index;
  final int gen;
  final Set<String> collapsed;

  ShellState copyWith({int? index, int? gen, Set<String>? collapsed}) =>
      ShellState(
        index: index ?? this.index,
        gen: gen ?? this.gen,
        collapsed: collapsed ?? this.collapsed,
      );

  @override
  List<Object?> get props => [
    index,
    gen,
    (collapsed.toList()..sort()).join('|'),
  ];
}

/// منطق الشل: الشاشة الحالية فى العنوان، الرجوع/التقدّم بتاع المتصفح،
/// والأقسام المقفولة اللى بتتحفظ فى المتصفح فتفضل زى ما سابها.
class ShellCubit extends Cubit<ShellState> {
  StreamSubscription<html.PopStateEvent>? _pop;

  // الأقسام المقفولة في القايمة الجانبية: بتتحفظ في المتصفح فتفضل زي ما سابها
  static const _collapsedKey = 'sahaba.nav.collapsed';

  // The screen lives in the address bar and, as a backup, in this tab's
  // sessionStorage: some phone browsers reload the address the tab first
  // opened (or the root) instead of the one showing, and the app has to come
  // back to the screen the user was actually on.
  static const _routeKey = 'sahaba.screen';

  ShellCubit() : super(const ShellState(index: 0, gen: 0, collapsed: {})) {
    final start = _startIndex();
    final collapsed = _loadCollapsed();
    // القسم اللي فيه الشاشة الحالية بيفضل مفتوح دايماً، وإلا المستخدم يضيع.
    if (collapsed.remove(appRoutes[start].group)) _saveCollapsed(collapsed);
    _writeUrl(appRoutes[start].path);
    _storePath(appRoutes[start].path);
    emit(ShellState(index: start, gen: 0, collapsed: collapsed));
    _pop = html.window.onPopState.listen((_) => _onPopState());
  }

  void _onPopState() {
    final k = _indexOfPath(_urlPath()) ?? 0;
    emit(state.copyWith(index: k, gen: state.gen + 1));
    _storePath(appRoutes[k].path);
    _writeUrl(appRoutes[k].path);
  }

  void go(int k) {
    if (k == state.index) return;
    try {
      html.window.history.pushState(null, '', '/${appRoutes[k].path}');
    } catch (_) {}
    _storePath(appRoutes[k].path);
    final collapsed = {...state.collapsed};
    if (collapsed.remove(appRoutes[k].group)) _saveCollapsed(collapsed);
    emit(state.copyWith(index: k, gen: state.gen + 1, collapsed: collapsed));
  }

  void toggleGroup(String g) {
    final collapsed = {...state.collapsed};
    if (!collapsed.remove(g)) collapsed.add(g);
    _saveCollapsed(collapsed);
    emit(state.copyWith(collapsed: collapsed));
  }

  static Set<String> _loadCollapsed() {
    try {
      final raw = html.window.localStorage[_collapsedKey];
      if (raw == null || raw.isEmpty) return <String>{};
      return raw.split('|').where((e) => e.isNotEmpty).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  static void _saveCollapsed(Set<String> collapsed) {
    try {
      html.window.localStorage[_collapsedKey] = collapsed.join('|');
    } catch (_) {}
  }

  static int? _indexOfPath(String? path) {
    if (path == null || path.isEmpty) return null;
    final k = appRoutes.indexWhere((r) => r.path == path);
    return k < 0 ? null : k;
  }

  static String? _urlPath() {
    final seg = Uri.base.pathSegments.where((e) => e.isNotEmpty).toList();
    return seg.isEmpty ? null : seg.first;
  }

  static String? _storedPath() {
    try {
      return html.window.sessionStorage[_routeKey];
    } catch (_) {
      return null;
    }
  }

  /// True when the browser reloaded this tab (splash.js records how the page
  /// was loaded). A reload must come back to the screen the user was on, even
  /// if the browser reloaded an older address.
  static bool _wasReload() {
    try {
      return html.window.sessionStorage['sahaba.load'] == 'reload';
    } catch (_) {
      return false;
    }
  }

  static void _storePath(String path) {
    try {
      html.window.sessionStorage[_routeKey] = path;
    } catch (_) {}
  }

  /// Rewrite the address bar without adding a history entry.
  static void _writeUrl(String path) {
    try {
      html.window.history.replaceState(null, '', '/$path');
    } catch (_) {}
  }

  /// The screen to open. A reload reopens the screen this tab was last on.
  /// Otherwise the address wins when it names a screen (deep link or a typed
  /// URL), then the last screen in this tab, then the overview.
  static int _startIndex() {
    final stored = _indexOfPath(_storedPath());
    if (_wasReload() && stored != null) return stored;
    return _indexOfPath(_urlPath()) ?? stored ?? 0;
  }

  @override
  Future<void> close() {
    _pop?.cancel();
    return super.close();
  }
}
