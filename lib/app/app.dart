import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/mfa_code_page.dart';
import '../features/auth/presentation/mfa_enroll_page.dart';
import '../features/auth/presentation/reset_password_page.dart';
import '../features/shell/presentation/shell.dart';
import 'app_cubit.dart';
import 'app_repo.dart';
import 'theme.dart';

class AdminApp extends StatelessWidget {
  final Map<String, String>? recovery;

  /// A message the login screen shows on boot, such as an expired-link notice.
  final String? linkNotice;

  /// بيتبدّل بـfake فى الاختبارات.
  final AppRepo? repo;
  const AdminApp({super.key, this.recovery, this.linkNotice, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        AppCubit(recovery: recovery, linkNotice: linkNotice, repo: repo),
    child: const _AdminAppView(),
  );
}

class _AdminAppView extends StatefulWidget {
  const _AdminAppView();

  @override
  State<_AdminAppView> createState() => _AdminAppViewState();
}

class _AdminAppViewState extends State<_AdminAppView> {
  final _nav = GlobalKey<NavigatorState>();

  AppCubit get _cubit => context.read<AppCubit>();

  @override
  void initState() {
    super.initState();
    // A recovery link wins over any stored session: it must land on the
    // set-new-password screen even when the device still has a login saved.
    Api.onSessionExpired = () {
      if (!mounted) return;
      _cubit.sessionExpired();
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
    final cubit = _cubit;
    if (cubit.mfaGateOpen) return;
    cubit.mfaGateOpen = true;
    try {
      final nav = _nav.currentState;
      if (nav == null) return;
      String? factor;
      try {
        factor = await cubit.pendingMfaFactor();
      } on ApiException catch (e) {
        if (mounted) cubit.setNotice(errText(e));
        return;
      }
      if (!mounted) return;
      final id = factor;
      final ok = await nav.push<bool>(
        MaterialPageRoute(
          builder: (_) =>
              id != null ? MfaCodePage(factorId: id) : const MfaEnrollPage(),
        ),
      );
      if (ok != true) return;
      await cubit.verifyAdmin();
      if (!mounted) return;
      cubit.resetShell();
    } catch (_) {
      // لو فضل مرفوض، الشاشة اللى فشلت بتبقى لسه بتعرض خطأها وزر المحاولة.
    } finally {
      cubit.mfaGateOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    return BlocBuilder<AppCubit, AppState>(
      builder: (context, st) => MaterialApp(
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
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        theme: buildTheme(),
        scrollBehavior: const AppScrollBehavior(),
        home: st.recovery != null
            ? ResetPasswordPage(
                recovery: st.recovery!,
                onDone: cubit.recoveryDone,
                onCancel: cubit.recoveryCancel,
              )
            : st.signedIn
            ? Shell(key: st.shellKey, onLogout: () => cubit.logout())
            : LoginPage(notice: st.notice, onDone: cubit.loginDone),
      ),
    );
  }
}
