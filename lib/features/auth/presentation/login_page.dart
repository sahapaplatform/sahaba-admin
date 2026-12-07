import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/login_repo.dart';
import '../state/login_cubit.dart';
import 'forgot_password_dialog.dart';
import 'mfa_code_page.dart';
import 'mfa_enroll_page.dart';

/// شاشة الدخول. الويدجت بيرسم LoginState بس، والتنقّل بيتم حسب LoginStep،
/// وكل النداءات فى LoginCubit.
class LoginPage extends StatelessWidget {
  final VoidCallback onDone;
  final String? notice;

  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final LoginRepo? repo;
  const LoginPage({super.key, required this.onDone, this.notice, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => LoginCubit(repo: repo, notice: notice),
        child: _LoginBody(onDone: onDone),
      );
}

class _LoginBody extends StatefulWidget {
  final VoidCallback onDone;
  const _LoginBody({required this.onDone});

  @override
  State<_LoginBody> createState() => _LoginBodyState();
}

class _LoginBodyState extends State<_LoginBody> {
  final _e = TextEditingController();
  final _p = TextEditingController();

  @override
  void dispose() {
    _p.clear();
    _e.dispose();
    _p.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final c = context.read<LoginCubit>();
    final step = await c.submit(_e.text, _p.text);
    if (!mounted) return;
    // The password must not outlive the sign-in: clear the field so the
    // value is not left in the page (and its accessibility tree) afterwards.
    if (step is! LoginStepFailed) _p.clear();
    switch (step) {
      case LoginStepFailed():
        return;
      case LoginStepDone():
        widget.onDone();
      case LoginStepCode(:final factorId):
        final ok = await Navigator.of(context)
            .push<bool>(MaterialPageRoute(builder: (_) => MfaCodePage(factorId: factorId)));
        await _second(ok, kMfaCodeRequired);
      case LoginStepEnroll():
        final ok = await Navigator.of(context)
            .push<bool>(MaterialPageRoute(builder: (_) => const MfaEnrollPage()));
        await _second(ok, kMfaEnrollRequired);
    }
  }

  /// بعد خطوة التحقق التانية: لو المستخدم لغى بنقفل الجلسة الناقصة،
  /// ولو نجح بنعيد فحص الحقوق وندخل.
  Future<void> _second(bool? ok, String cancelMsg) async {
    if (!mounted) return;
    final c = context.read<LoginCubit>();
    if (ok != true) {
      await c.abort(cancelMsg);
      return;
    }
    final err = await c.afterSecondStep();
    if (!mounted) return;
    if (err == null) widget.onDone();
  }

  Future<void> _forgot() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (c) => ForgotPasswordDialog(initial: _e.text),
    );
    if (sent == true && mounted) {
      // Same message whether or not the email is registered, so the screen
      // can't be used to find out which emails have an account.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(kResetLinkSentHint)));
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<LoginCubit, LoginState>(
        builder: (context, s) => Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Image.asset('assets/images/logo-horizontal.png', height: 96),
                          const SizedBox(height: AppSpacing.md),
                          const Text(kCloudDashboardTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: AppText.size2xl, fontWeight: FontWeight.bold)),
                          const SizedBox(height: AppSpacing.xl),
                          TextField(
                            controller: _e,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            decoration: const InputDecoration(labelText: kEmail, border: OutlineInputBorder()),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _p,
                            obscureText: true,
                            textDirection: TextDirection.ltr,
                            onSubmitted: (_) => _go(),
                            decoration: const InputDecoration(labelText: kPassword, border: OutlineInputBorder()),
                          ),
                          if (s.err != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(s.err!, style: TextStyle(color: kDanger)),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          FilledButton(
                            onPressed: s.busy ? null : _go,
                            child: s.busy
                                ? const SizedBox(
                                    height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Text(kSignIn),
                          ),
                          TextButton(
                            onPressed: s.busy ? null : _forgot,
                            child: const Text(kForgotPassword),
                          ),
                        ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
