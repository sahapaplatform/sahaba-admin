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

  static int _fromUrl() {
    final seg = Uri.base.pathSegments.where((e) => e.isNotEmpty).toList();
    return routeIndexForPath(seg.isEmpty ? null : seg.first);
  }

  @override
  void initState() {
    super.initState();
    _i = _fromUrl();
    html.window.history.replaceState(null, '', '/${appRoutes[_i].path}');
    _pop = html.window.onPopState.listen((_) {
      if (!mounted) return;
      setState(() {
        _i = _fromUrl();
        _gen++;
      });
    });
  }

  @override
  void dispose() {
    _pop?.cancel();
    super.dispose();
  }

  void _go(int k) {
    if (k == _i) return;
    html.window.history.pushState(null, '', '/${appRoutes[k].path}');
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
