// ignore: deprecated_member_use
import 'dart:html' as html;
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

/// Reads the password-recovery session Supabase puts in the URL fragment
/// after the emailed link is clicked, and strips it from the address bar.
Map<String, String>? _recoveryFromUrl() {
  try {
    final frag = Uri.base.fragment;
    if (frag.isEmpty) return null;
    final q = Uri.splitQueryString(frag);
    if (q['type'] == 'recovery' && (q['access_token'] ?? '').isNotEmpty) {
      // ignore: deprecated_member_use
      html.window.history.replaceState(null, '', '/');
      return q;
    }
  } catch (_) {}
  return null;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final recovery = _recoveryFromUrl();
  await Api.i.restore();
  runApp(AdminApp(recovery: recovery));
}

class AdminApp extends StatefulWidget {
  final Map<String, String>? recovery;
  const AdminApp({super.key, this.recovery});
  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  bool _in = false;
  Map<String, String>? _recovery;
  String? _notice;

  @override
  void initState() {
    super.initState();
    // A recovery link wins over any stored session: it must land on the
    // set-new-password screen even when the device still has a login saved.
    _recovery = widget.recovery;
    _in = Api.i.signedIn && _recovery == null;
    Api.onSessionExpired = () {
      if (!mounted) return;
      setState(() {
        _in = false;
        _recovery = null;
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
        fontFamily: 'Cairo',
        fontFamilyFallback: const ['Noto Sans Arabic', 'Segoe UI', 'Roboto', 'sans-serif'],
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.3),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.35),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.4),
          titleSmall: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.4),
          bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.6),
          bodySmall: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, height: 1.5),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.4),
          labelMedium: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.4),
          labelSmall: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.4),
        ),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
        inputDecorationTheme: InputDecorationTheme(labelStyle: const TextStyle(height: 1.2, fontSize: 14), floatingLabelStyle: const TextStyle(height: 1.2, fontSize: 13), contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent, insetPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 24)),
        cardTheme: const CardThemeData(color: Colors.white, elevation: 0.5, margin: EdgeInsets.zero),
      ),
      home: _recovery != null
          ? ResetPasswordPage(
              recovery: _recovery!,
              onDone: () => setState(() {
                _recovery = null;
                _in = true;
                _notice = null;
              }),
              onCancel: () => setState(() => _recovery = null),
            )
          : _in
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

  Future<void> _forgot() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (c) => _ForgotDialog(initial: _e.text),
    );
    if (sent == true && mounted) {
      // Same message whether or not the email is registered, so the screen
      // can't be used to find out which emails have an account.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'لو الإيميل ده مسجل عندنا، هيوصلك لينك تعيّن بيه كلمة سر جديدة خلال دقيقة. بص على السبام كمان.')));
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
                TextButton(
                  onPressed: _busy ? null : _forgot,
                  child: const Text('نسيت كلمة السر؟'),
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

class _ForgotDialog extends StatefulWidget {
  final String initial;
  const _ForgotDialog({this.initial = ''});
  @override
  State<_ForgotDialog> createState() => _ForgotDialogState();
}

class _ForgotDialogState extends State<_ForgotDialog> {
  late final TextEditingController _e = TextEditingController(text: widget.initial);
  bool _busy = false;
  String? _err;

  Future<void> _send() async {
    final mail = _e.text.trim();
    if (!mail.contains('@') || !mail.contains('.')) {
      setState(() => _err = 'اكتب الإيميل صح');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await Api.i.requestPasswordReset(mail);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _err = errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('نسيت كلمة السر؟', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('هنبعتلك لينك على إيميلك تعيّن بيه كلمة سر جديدة. اللينك صالح لمدة ساعة.'),
        const SizedBox(height: 12),
        TextField(
          controller: _e,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofocus: true,
          onSubmitted: (_) => _send(),
          decoration: const InputDecoration(labelText: 'الإيميل', border: OutlineInputBorder()),
        ),
        if (_err != null) ...[
          const SizedBox(height: 8),
          Text(_err!, style: TextStyle(color: Colors.red.shade700)),
        ],
      ]),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(
          onPressed: _busy ? null : _send,
          child: _busy
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('إرسال اللينك'),
        ),
      ],
    );
  }
}

class ResetPasswordPage extends StatefulWidget {
  final Map<String, String> recovery;
  final VoidCallback onDone;
  final VoidCallback onCancel;
  const ResetPasswordPage({super.key, required this.recovery, required this.onDone, required this.onCancel});
  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _busy = false;
  bool _linkDead = false;
  String? _err;

  Future<void> _go() async {
    final p1 = _p1.text;
    if (p1.length < 12) {
      setState(() => _err = 'كلمة السر لازم تكون 12 حرف على الأقل');
      return;
    }
    if (p1 != _p2.text) {
      setState(() => _err = 'كلمتا السر مش متطابقتين');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await Api.i.completePasswordReset(accessToken: widget.recovery['access_token']!, newPassword: p1);
      widget.onDone();
    } catch (e) {
      setState(() {
        _err = errText(e);
        if (e is ApiException && e.code == 'RESET_LINK_EXPIRED') _linkDead = true;
      });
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
                  const Icon(Icons.lock_reset, size: 44, color: kBrand),
                  const SizedBox(height: 8),
                  const Text('إعادة تعيين كلمة السر',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('اكتب كلمة سر جديدة للوحة التحكم', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _p1,
                    obscureText: true,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'كلمة السر الجديدة', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _p2,
                    obscureText: true,
                    textDirection: TextDirection.ltr,
                    onSubmitted: (_) => _go(),
                    decoration: const InputDecoration(labelText: 'تأكيد كلمة السر', border: OutlineInputBorder()),
                  ),
                  if (_err != null) ...[
                    const SizedBox(height: 12),
                    Text(_err!, style: TextStyle(color: Colors.red.shade700)),
                    if (_linkDead)
                      const Text('ارجع لشاشة الدخول واطلب لينك جديد من «نسيت كلمة السر؟».',
                          style: TextStyle(fontSize: 12)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _go,
                    child: _busy
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('حفظ كلمة السر'),
                  ),
                  TextButton(onPressed: _busy ? null : widget.onCancel, child: const Text('رجوع لتسجيل الدخول')),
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
