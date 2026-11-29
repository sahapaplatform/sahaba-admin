import 'dart:async';
// ignore: deprecated_member_use
import 'dart:html' as html;
import 'package:material_ui/material_ui.dart';
import '../../core/common.dart';
import '../overview/overview_page.dart';
import '../orders/orders_page.dart';
import '../restaurants/restaurants_page.dart';
import '../menu/menu_page.dart';
import '../modifiers/modifiers_page.dart';
import '../coupons/coupons_page.dart';
import '../zones/zones_page.dart';
import '../locations/locations_page.dart';
import '../plans/plans_page.dart';
import '../payments/payments_page.dart';
import '../audit/audit_page.dart';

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

  static const _paths = <String>[
    'overview', 'orders', 'restaurants', 'menu', 'modifiers', 'coupons',
    'zones', 'locations', 'plans', 'payments', 'audit',
  ];

  static int _fromUrl() {
    final seg = Uri.base.pathSegments.where((e) => e.isNotEmpty).toList();
    if (seg.isEmpty) return 0;
    final k = _paths.indexOf(seg.first);
    return k < 0 ? 0 : k;
  }

  @override
  void initState() {
    super.initState();
    _i = _fromUrl();
    html.window.history.replaceState(null, '', '/${_paths[_i]}');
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
    html.window.history.pushState(null, '', '/${_paths[k]}');
    setState(() {
      _i = k;
      _gen++;
    });
  }

  static const _items = <(String, IconData)>[
    ('نظرة عامة', Icons.dashboard_outlined),
    ('الطلبات', Icons.receipt_long_outlined),
    ('المطاعم', Icons.storefront_outlined),
    ('المنيو', Icons.menu_book_outlined),
    ('إضافات المنيو', Icons.add_circle_outline),
    ('الكوبونات', Icons.local_offer_outlined),
    ('مناطق التوصيل', Icons.map_outlined),
    ('المحافظات والأحياء', Icons.location_city_outlined),
    ('الخطط والاشتراكات', Icons.workspace_premium_outlined),
    ('المدفوعات', Icons.payments_outlined),
    ('سجل العمليات', Icons.history),
  ];

  Widget _page() {
    switch (_i) {
      case 0:
        return OverviewPage(key: ValueKey('$_i-$_gen'), goTo: _go);
      case 1:
        return OrdersPage(key: ValueKey('$_i-$_gen'));
      case 2:
        return RestaurantsPage(key: ValueKey('$_i-$_gen'));
      case 3:
        return MenuPage(key: ValueKey('$_i-$_gen'));
      case 4:
        return ModifiersPage(key: ValueKey('$_i-$_gen'));
      case 5:
        return CouponsPage(key: ValueKey('$_i-$_gen'));
      case 6:
        return ZonesPage(key: ValueKey('$_i-$_gen'));
      case 7:
        return LocationsPage(key: ValueKey('$_i-$_gen'));
      case 8:
        return PlansPage(key: ValueKey('$_i-$_gen'));
      case 9:
        return PaymentsPage(key: ValueKey('$_i-$_gen'));
      default:
        return AuditPage(key: ValueKey('$_i-$_gen'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 700) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_items[_i].$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                  for (var k = 0; k < _items.length; k++)
                    ListTile(
                      leading: Icon(_items[k].$2, color: k == _i ? kBrand : null),
                      title: Text(_items[k].$1, style: TextStyle(fontWeight: k == _i ? FontWeight.bold : null)),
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
        for (final it in _items)
          NavigationRailDestination(icon: Icon(it.$2), label: Text(it.$1)),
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
