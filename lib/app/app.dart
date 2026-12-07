import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import '../core/core.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/mfa_code_page.dart';
import '../features/auth/presentation/mfa_enroll_page.dart';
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
  final _nav = GlobalKey<NavigatorState>();
  bool _in = false;

  /// بوابة واحدة للتحقق بخطوتين: بتتفتح مرة واحدة مهما كترت النداءات اللى
  /// ردّت MFA_REQUIRED، والشل بيتعاد بناؤه بعد نجاحها.
  bool _mfaGate = false;
  Key _shellKey = UniqueKey();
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
        _notice = kSessionExpired;
      });
    };
    Api.onMfaRequired = _openMfaGate;
  }

  @override
  void dispose() {
    Api.onSessionExpired = null;
    Api.onMfaRequired = null;
    super.dispose();
  }

  /// أى نداء أدمن بيرد 401 MFA_REQUIRED بيعدّى من هنا: بنفتح شاشة الكود لو
  /// فيه عامل مفعّل، أو شاشة التفعيل لو مفيش، وبعد النجاح بنعيد فحص الحقوق
  /// ونعيد بناء الشل بداتا جديدة. مفيش sign-out فى المسار ده.
  Future<void> _openMfaGate() async {
    if (_mfaGate) return;
    _mfaGate = true;
    try {
      final nav = _nav.currentState;
      if (nav == null) return;
      String? factor;
      try {
        factor = await Api.i.pendingMfaFactor();
      } on ApiException catch (e) {
        if (mounted) setState(() => _notice = errText(e));
        return;
      }
      if (!mounted) return;
      final id = factor;
      final ok = await nav.push<bool>(MaterialPageRoute(
        builder: (_) => id != null ? MfaCodePage(factorId: id) : const MfaEnrollPage(),
      ));
      if (ok != true) return;
      await Api.i.verifyAdmin();
      if (!mounted) return;
      setState(() => _shellKey = UniqueKey());
    } catch (_) {
      // لو فضل مرفوض، الشاشة اللى فشلت بتبقى لسه بتعرض خطأها وزر المحاولة.
    } finally {
      _mfaGate = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _nav,
      title: kAppName,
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
              ? Shell(key: _shellKey, onLogout: () async {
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

