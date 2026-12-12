import '../../../core/platform/browser.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/routes.dart';

/// حالة الشل: الشاشة الحالية، رقم الجيل (بيتغيّر لما ننتقل عشان الشاشة تحمّل
/// داتا جديدة)، والأقسام المقفولة فى القايمة الجانبية، والقايمة نفسها
/// مفتوحة ولا مقفولة.
class ShellState extends Equatable {
  const ShellState({
    required this.index,
    required this.gen,
    required this.collapsed,
    this.newCampaign = false,
    this.navOpen = true,
  });

  final int index;
  final int gen;
  final Set<String> collapsed;

  /// القايمة الجانبية مفتوحة ولا مقفولة. بتتحفظ في المتصفح فتفضل زي ما
  /// سابها حتى بعد إعادة تحميل الصفحة. على الموبايل الدرج بيتفتح على الطلب
  /// وبيقفل بالكامل، فالقيمة دي بتخص الديسكتوب والتابلت.
  final bool navOpen;

  /// الشاشة اتفتحت من `/campaigns/new`: شاشة الإعلانات لازم تفتح حوار حملة جديدة.
  final bool newCampaign;

  ShellState copyWith({
    int? index,
    int? gen,
    Set<String>? collapsed,
    bool? newCampaign,
    bool? navOpen,
  }) =>
      ShellState(
        index: index ?? this.index,
        gen: gen ?? this.gen,
        collapsed: collapsed ?? this.collapsed,
        newCampaign: newCampaign ?? this.newCampaign,
        navOpen: navOpen ?? this.navOpen,
      );

  @override
  List<Object?> get props => [
    index,
    gen,
    (collapsed.toList()..sort()).join('|'),
    newCampaign,
    navOpen,
  ];
}

/// منطق الشل: الشاشة الحالية فى العنوان، الرجوع/التقدّم بتاع المتصفح،
/// والأقسام المقفولة اللى بتتحفظ فى المتصفح فتفضل زى ما سابها.
class ShellCubit extends Cubit<ShellState> {
  void Function()? _stopPop;

  // الأقسام المقفولة في القايمة الجانبية: بتتحفظ في المتصفح فتفضل زي ما سابها
  static const _collapsedKey = 'sahaba.nav.collapsed';

  // القايمة الجانبية نفسها مفتوحة ولا مقفولة (١ مفتوحة / ٠ مقفولة).
  static const _navOpenKey = 'sahaba.nav.open';

  // The screen lives in the address bar and, as a backup, in this tab's
  // sessionStorage: some phone browsers reload the address the tab first
  // opened (or the root) instead of the one showing, and the app has to come
  // back to the screen the user was actually on.
  static const _routeKey = 'sahaba.screen';

  ShellCubit() : super(const ShellState(index: 0, gen: 0, collapsed: {})) {
    final newCampaign = isNewCampaignPath(_urlPath());
    final start = _startIndex();
    final collapsed = _loadCollapsed();
    // القسم اللي فيه الشاشة الحالية بيفضل مفتوح دايماً، وإلا المستخدم يضيع.
    if (collapsed.remove(appRoutes[start].group)) _saveCollapsed(collapsed);
    // `/campaigns/new` بيفضل في العنوان زي ما هو، فالريفريش يفتح نفس الحوار.
    _writeUrl(newCampaign ? '$kNewCampaignPath/new' : appRoutes[start].path);
    _storePath(appRoutes[start].path);
    emit(ShellState(
      index: start,
      gen: 0,
      collapsed: collapsed,
      newCampaign: newCampaign,
      navOpen: _loadNavOpen(),
    ));
    _stopPop = Browser.onPopState(_onPopState);
  }

  void _onPopState() {
    final path = _urlPath();
    final newCampaign = isNewCampaignPath(path);
    final k = newCampaign ? routeIndex('ads') : (_indexOfPath(path) ?? 0);
    emit(state.copyWith(index: k, gen: state.gen + 1, newCampaign: newCampaign));
    _storePath(appRoutes[k].path);
    _writeUrl(newCampaign ? '$kNewCampaignPath/new' : appRoutes[k].path);
  }

  void go(int k) {
    if (k == state.index) return;
    try {
      Browser.pushPath('/${appRoutes[k].path}');
    } catch (_) {}
    _storePath(appRoutes[k].path);
    final collapsed = {...state.collapsed};
    if (collapsed.remove(appRoutes[k].group)) _saveCollapsed(collapsed);
    emit(state.copyWith(index: k, gen: state.gen + 1, collapsed: collapsed, newCampaign: false));
  }

  /// فتح/قفل القايمة الجانبية. الحالة بتتحفظ في المتصفح على طول، فإعادة
  /// تحميل الصفحة بترجعها زي ما الأدمن سابها.
  void toggleNav() => setNavOpen(!state.navOpen);

  void setNavOpen(bool open) {
    if (open == state.navOpen) return;
    _saveNavOpen(open);
    emit(state.copyWith(navOpen: open));
  }

  void toggleGroup(String g) {
    final collapsed = {...state.collapsed};
    if (!collapsed.remove(g)) collapsed.add(g);
    _saveCollapsed(collapsed);
    emit(state.copyWith(collapsed: collapsed));
  }

  /// القايمة بتفتح افتراضيًا لو مفيش قيمة محفوظة (زي الأول بالظبط).
  static bool _loadNavOpen() {
    try {
      return Browser.readLocal(_navOpenKey) != '0';
    } catch (_) {
      return true;
    }
  }

  static void _saveNavOpen(bool open) {
    try {
      Browser.writeLocal(_navOpenKey, open ? '1' : '0');
    } catch (_) {}
  }

  static Set<String> _loadCollapsed() {
    try {
      final raw = Browser.readLocal(_collapsedKey);
      if (raw == null || raw.isEmpty) return <String>{};
      return raw.split('|').where((e) => e.isNotEmpty).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  static void _saveCollapsed(Set<String> collapsed) {
    try {
      Browser.writeLocal(_collapsedKey, collapsed.join('|'));
    } catch (_) {}
  }

  static int? _indexOfPath(String? path) {
    if (path == null || path.isEmpty) return null;
    final c = canonicalPath(path);
    final k = appRoutes.indexWhere((r) => r.path == c);
    return k < 0 ? null : k;
  }

  static String? _urlPath() {
    final seg = Uri.base.pathSegments.where((e) => e.isNotEmpty).toList();
    return seg.isEmpty ? null : seg.first;
  }

  static String? _storedPath() {
    try {
      return Browser.readSession(_routeKey);
    } catch (_) {
      return null;
    }
  }

  /// True when the browser reloaded this tab (splash.js records how the page
  /// was loaded). A reload must come back to the screen the user was on, even
  /// if the browser reloaded an older address.
  static bool _wasReload() {
    try {
      return Browser.readSession('sahaba.load') == 'reload';
    } catch (_) {
      return false;
    }
  }

  static void _storePath(String path) {
    try {
      Browser.writeSession(_routeKey, path);
    } catch (_) {}
  }

  /// Rewrite the address bar without adding a history entry.
  static void _writeUrl(String path) {
    try {
      Browser.replacePath('/$path');
    } catch (_) {}
  }

  /// The screen to open. A reload reopens the screen this tab was last on.
  /// Otherwise the address wins when it names a screen (deep link or a typed
  /// URL), then the last screen in this tab, then the overview.
  static int _startIndex() {
    final path = _urlPath();
    if (isNewCampaignPath(path)) return routeIndex('ads');
    final stored = _indexOfPath(_storedPath());
    if (_wasReload() && stored != null) return stored;
    return _indexOfPath(path) ?? stored ?? 0;
  }

  @override
  Future<void> close() {
    _stopPop?.call();
    return super.close();
  }
}
