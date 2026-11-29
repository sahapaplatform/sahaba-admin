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
        return OverviewPage(key: UniqueKey(), goTo: (n) => setState(() => _i = n));
      case 1:
        return OrdersPage(key: UniqueKey());
      case 2:
        return RestaurantsPage(key: UniqueKey());
      case 3:
        return MenuPage(key: UniqueKey());
      case 4:
        return ModifiersPage(key: UniqueKey());
      case 5:
        return CouponsPage(key: UniqueKey());
      case 6:
        return ZonesPage(key: UniqueKey());
      case 7:
        return LocationsPage(key: UniqueKey());
      case 8:
        return PlansPage(key: UniqueKey());
      case 9:
        return PaymentsPage(key: UniqueKey());
      default:
        return AuditPage(key: UniqueKey());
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
                        setState(() => _i = k);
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
      onDestinationSelected: (v) => setState(() => _i = v),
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
