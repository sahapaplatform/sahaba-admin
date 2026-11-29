import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'api.dart';
import 'common.dart';
import 'pages/overview.dart';
import 'pages/orders.dart';
import 'pages/restaurants.dart';
import 'pages/menu.dart';
import 'pages/modifiers.dart';
import 'pages/coupons.dart';
import 'pages/zones.dart';
import 'pages/locations.dart';

import 'pages/plans.dart';
import 'pages/payments.dart';
import 'pages/audit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Api.i.restore();
  runApp(const AdminApp());
}

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});
  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  bool _in = Api.i.signedIn;
  String? _notice;

  @override
  void initState() {
    super.initState();
    Api.onSessionExpired = () {
      if (!mounted) return;
      setState(() {
        _in = false;
        _notice = 'انتهت الجلسة، سجّل الدخول من جديد';
      });
    };
  }

  @override
  void dispose() {
    Api.onSessionExpired = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Menue Admin',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kBrand).copyWith(primary: kBrand),
        useMaterial3: true,
        fontFamilyFallback: const ['Cairo', 'Tajawal', 'Noto Sans Arabic', 'Segoe UI', 'Roboto', 'sans-serif'],
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        dialogTheme: const DialogThemeData(insetPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 24)),
        cardTheme: const CardThemeData(color: Colors.white, elevation: 0.5, margin: EdgeInsets.zero),
      ),
      home: _in
          ? Shell(onLogout: () async {
              await Api.i.logout();
              setState(() => _in = false);
            })
          : LoginPage(
              notice: _notice,
              onDone: () => setState(() {
                _in = true;
                _notice = null;
              })),
    );
  }
}

class LoginPage extends StatefulWidget {
  final VoidCallback onDone;
  final String? notice;
  const LoginPage({super.key, required this.onDone, this.notice});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _e = TextEditingController();
  final _p = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void initState() {
    super.initState();
    _err = widget.notice;
  }

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await Api.i.login(_e.text, _p.text);
      widget.onDone();
    } catch (e) {
      setState(() => _err = errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
         padding: const EdgeInsets.all(12),
         child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Icon(Icons.restaurant_menu, size: 44, color: kBrand),
                const SizedBox(height: 8),
                const Text('لوحة تحكم Menue',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(
                  controller: _e,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: 'الإيميل', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _p,
                  obscureText: true,
                  textDirection: TextDirection.ltr,
                  onSubmitted: (_) => _go(),
                  decoration: const InputDecoration(labelText: 'كلمة السر', border: OutlineInputBorder()),
                ),
                if (_err != null) ...[
                  const SizedBox(height: 12),
                  Text(_err!, style: TextStyle(color: Colors.red.shade700)),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _go,
                  child: _busy
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('دخول'),
                ),
              ]),
            ),
          ),
         ),
        ),
      ),
    );
  }
}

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
                  Text('Menue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                Text('Menue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
