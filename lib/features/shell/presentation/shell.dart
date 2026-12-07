import 'dart:async';
// ignore: deprecated_member_use
import 'dart:html' as html;
import 'package:material_ui/material_ui.dart';
import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../auth/presentation/mfa_enroll_page.dart';

class Shell extends StatefulWidget {
  final VoidCallback onLogout;
  const Shell({super.key, required this.onLogout});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  // Bumped only when the user navigates, so a page reloads its data on
  // navigation but is never rebuilt by keyboard, resize or other rebuilds.
  int _gen = 0;
  StreamSubscription<html.PopStateEvent>? _pop;

  // الأقسام المقفولة في القايمة الجانبية: بتتحفظ في المتصفح فتفضل زي ما سابها
  static const _collapsedKey = 'sahaba.nav.collapsed';
  final Set<String> _collapsed = <String>{};

  static Set<String> _loadCollapsed() {
    try {
      final raw = html.window.localStorage[_collapsedKey];
      if (raw == null || raw.isEmpty) return <String>{};
      return raw.split('|').where((e) => e.isNotEmpty).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  void _saveCollapsed() {
    try {
      html.window.localStorage[_collapsedKey] = _collapsed.join('|');
    } catch (_) {}
  }

  void _toggleGroup(String g) {
    setState(() {
      if (!_collapsed.remove(g)) _collapsed.add(g);
    });
    _saveCollapsed();
  }

  /// القسم اللي فيه الشاشة الحالية بيفضل مفتوح دايماً، وإلا المستخدم يضيع.
  void _openGroupOf(int k) {
    if (_collapsed.remove(appRoutes[k].group)) _saveCollapsed();
  }

  // The screen lives in the address bar and, as a backup, in this tab's
  // sessionStorage: some phone browsers reload the address the tab first
  // opened (or the root) instead of the one showing, and the app has to come
  // back to the screen the user was actually on.
  static const _routeKey = 'sahaba.screen';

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
  void initState() {
    super.initState();
    _i = _startIndex();
    _collapsed.addAll(_loadCollapsed());
    _openGroupOf(_i);
    _writeUrl(appRoutes[_i].path);
    _storePath(appRoutes[_i].path);
    _pop = html.window.onPopState.listen((_) {
      if (!mounted) return;
      final k = _indexOfPath(_urlPath()) ?? 0;
      setState(() {
        _i = k;
        _gen++;
      });
      _storePath(appRoutes[k].path);
      _writeUrl(appRoutes[k].path);
    });
  }

  @override
  void dispose() {
    _pop?.cancel();
    super.dispose();
  }

  void _go(int k) {
    if (k == _i) return;
    try {
      html.window.history.pushState(null, '', '/${appRoutes[k].path}');
    } catch (_) {}
    _storePath(appRoutes[k].path);
    setState(() {
      _i = k;
      _gen++;
      _openGroupOf(k);
    });
  }

  Widget _page() => appRoutes[_i].build(ValueKey('$_i-$_gen'), _go);

  /// القايمة الجانبية: كل قسم عنوان بيتفتح ويقفل، وجواه شاشاته.
  /// labels=false بيعرض أيقونات بس (شاشة متوسطة العرض).
  Widget _menu({required bool labels, VoidCallback? afterTap}) {
    // الأقسام بترتيب ظهورها في appRoutes
    final sections = <String, List<int>>{};
    for (var k = 0; k < appRoutes.length; k++) {
      sections.putIfAbsent(appRoutes[k].group, () => <int>[]).add(k);
    }
    final items = <Widget>[];
    sections.forEach((group, idxs) {
      // مجموعة بعنصر واحد اسمه نفس اسم المجموعة: عنوان المجموعة تكرار للاسم،
      // فبنعرض العنصر بس. العنوان بيرجع لوحده لو المجموعة بقى فيها أكتر من عنصر.
      final soloSameName = idxs.length == 1 && appRoutes[idxs.first].title == group;
      final open = soloSameName || !labels || !_collapsed.contains(group);
      if (labels && !soloSameName) {
        final activeInside = idxs.contains(_i);
        items.add(Padding(
          padding: const EdgeInsets.fromLTRB(10, 5, 10, 1),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _toggleGroup(group),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(children: [
                  AnimatedRotation(
                    turns: open ? 0 : -0.25,
                    duration: const Duration(milliseconds: 160),
                    child: Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey.shade500),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(group,
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.grey.shade600,
                              letterSpacing: .2))),
                  if (!open && activeInside)
                    Text(appRoutes[_i].title,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kBrand)),
                ]),
              ),
            ),
          ),
        ));
      } else if (!labels) {
        items.add(const Padding(
            padding: EdgeInsets.fromLTRB(14, 8, 14, 8), child: Divider(height: 1)));
      }
      if (!open) return; // القسم مقفول: شاشاته مخفية
      for (final k in idxs) {
        final r = appRoutes[k];
        final sel = k == _i;
        items.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Material(
            color: sel ? kBrandSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                if (afterTap != null) afterTap();
                _go(k);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: labels ? 12 : 8, vertical: 10),
                child: labels
                    ? Row(children: [
                        Icon(r.icon, size: 20, color: sel ? kBrand : Colors.grey.shade600),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(r.title,
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
                                    color: sel ? kBrand : Colors.grey.shade800))),
                      ])
                    : Align(
                        alignment: Alignment.center,
                        child: Icon(r.icon, size: 22, color: sel ? kBrand : Colors.grey.shade600)),
              ),
            ),
          ),
        ));
      }
    });
    return ListView(padding: const EdgeInsets.only(bottom: 12), children: items);
  }

  Widget _brand({required bool labels}) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
        child: Center(
          child: labels
              ? Image.asset('assets/images/logo-horizontal.png', height: 44, semanticLabel: 'سحابة')
              : Image.asset('assets/images/logo-icon.png', height: 32, width: 32, semanticLabel: 'سحابة'),
        ),
      );

  Future<void> _openMfa() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const MfaEnrollPage()));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 700) {
      return Scaffold(
        appBar: AppBar(
          title: Text(appRoutes[_i].title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0.5,
        ),
        drawer: Drawer(
          child: SafeArea(
            child: Column(children: [
              _brand(labels: true),
              const Divider(height: 1),
              Expanded(child: _menu(labels: true, afterTap: () => Navigator.pop(context))),
              const Divider(height: 1),
              ListTile(
                  leading: const Icon(Icons.security),
                  title: const Text('التحقق بخطوتين'),
                  onTap: () {
                    Navigator.pop(context);
                    _openMfa();
                  }),
              ListTile(leading: const Icon(Icons.logout), title: const Text('خروج'), onTap: widget.onLogout),
            ]),
          ),
        ),
        body: _page(),
      );
    }
    final labels = width >= 1000;
    return Scaffold(
      body: Row(children: [
        Container(
          width: labels ? 250 : 84,
          color: Colors.white,
          child: Column(children: [
            _brand(labels: labels),
            const Divider(height: 1),
            Expanded(child: _menu(labels: labels)),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: labels
                  ? TextButton.icon(
                      onPressed: _openMfa,
                      icon: const Icon(Icons.security, size: 18),
                      label: const Text('التحقق بخطوتين'))
                  : IconButton(
                      onPressed: _openMfa,
                      icon: const Icon(Icons.security),
                      tooltip: 'التحقق بخطوتين'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: labels
                  ? TextButton.icon(
                      onPressed: widget.onLogout,
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('خروج'))
                  : IconButton(onPressed: widget.onLogout, icon: const Icon(Icons.logout), tooltip: 'خروج'),
            ),
          ]),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: _page()),
      ]),
    );
  }
}
