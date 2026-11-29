import 'dart:async';
// ignore: deprecated_member_use
import 'dart:html' as html;
import 'package:material_ui/material_ui.dart';
import '../../../app/routes.dart';
import '../../../core/core.dart';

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

  // The screen lives in the address bar and, as a backup, in this tab's
  // sessionStorage: some phone browsers reload the address the tab first
  // opened (or the root) instead of the one showing, and the app has to come
  // back to the screen the user was actually on.
  static const _routeKey = 'menue.screen';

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
      return html.window.sessionStorage['menue.load'] == 'reload';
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
    });
  }

  Widget _page() => appRoutes[_i].build(ValueKey('$_i-$_gen'), _go);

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
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(children: [
                  Icon(Icons.restaurant_menu, color: kBrand),
                  SizedBox(width: 8),
                  Text('سحابة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ]),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(children: [
                  for (var k = 0; k < appRoutes.length; k++)
                    ListTile(
                      leading: Icon(appRoutes[k].icon, color: k == _i ? kBrand : null),
                      title: Text(appRoutes[k].title, style: TextStyle(fontWeight: k == _i ? FontWeight.bold : null)),
                      selected: k == _i,
                      onTap: () {
                        Navigator.pop(context);
                        _go(k);
                      },
                    ),
                ]),
              ),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.logout), title: const Text('خروج'), onTap: widget.onLogout),
            ]),
          ),
        ),
        body: _page(),
      );
    }
    final wide = width >= 1000;
    final rail = NavigationRail(
      selectedIndex: _i,
      extended: wide,
      labelType: wide ? NavigationRailLabelType.none : NavigationRailLabelType.all,
      onDestinationSelected: _go,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: wide
            ? const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.restaurant_menu, color: kBrand),
                SizedBox(width: 8),
                Text('سحابة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ])
            : const Icon(Icons.restaurant_menu, color: kBrand),
      ),
      trailing: Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout, size: 18),
              label: wide ? const Text('خروج') : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      destinations: [
        for (final it in appRoutes)
          NavigationRailDestination(icon: Icon(it.icon), label: Text(it.title)),
      ],
    );
    return Scaffold(
      body: Row(children: [
        LayoutBuilder(
          builder: (context, bc) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: bc.maxHeight),
              child: IntrinsicHeight(child: rail),
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: _page()),
      ]),
    );
  }
}
