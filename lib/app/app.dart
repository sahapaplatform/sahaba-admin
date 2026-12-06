import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import '../core/core.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/reset_password_page.dart';
import '../features/shell/presentation/shell.dart';
import 'theme.dart';

class AdminApp extends StatefulWidget {
  final Map<String, String>? recovery;

  /// A message the login screen shows on boot, such as an expired-link notice.
  final String? linkNotice;
  const AdminApp({super.key, this.recovery, this.linkNotice});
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
    _notice = widget.linkNotice;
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
      theme: buildTheme(),
      scrollBehavior: const AppScrollBehavior(),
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

