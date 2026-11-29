// ignore: deprecated_member_use
import 'dart:html' as html;
import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'core/api.dart';
import 'core/common.dart';
import 'features/auth/login_page.dart';
import 'features/auth/reset_password_page.dart';
import 'features/shell/shell.dart';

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
      title: 'سحابة',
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
        inputDecorationTheme: InputDecorationTheme(labelStyle: const TextStyle(fontSize: 14), floatingLabelStyle: const TextStyle(fontSize: 13), contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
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

