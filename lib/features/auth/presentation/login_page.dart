import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import 'mfa_code_page.dart';
import 'mfa_enroll_page.dart';
import 'forgot_password_dialog.dart';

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

  @override
  void dispose() {
    _p.clear();
    _e.dispose();
    _p.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      var needsMfa = false;
      try {
        await Api.i.login(_e.text, _p.text);
      } on ApiException catch (e) {
        // 401 MFA_REQUIRED بعد كلمة السر مش فشل دخول: الحساب محتاج خطوة تحقق
        // تانية — كود لو فيه عامل مفعّل، أو تفعيل لو مفيهوش.
        if (e.code != 'MFA_REQUIRED') rethrow;
        needsMfa = true;
      }
      // The password must not outlive the sign-in: clear the field so the
      // value is not left in the page (and its accessibility tree) afterwards.
      _p.clear();
      // With a verified second factor the password alone only gets an aal1
      // session, which the admin API refuses. The code is what makes it usable.
      final factor = await Api.i.pendingMfaFactor();
      if (factor != null) {
        if (!mounted) return;
        final ok = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => MfaCodePage(factorId: factor)),
        );
        if (ok != true) {
          await Api.i.logout();
          if (mounted) setState(() => _err = kMfaCodeRequired);
          return;
        }
      } else if (needsMfa) {
        // الحساب مفيهوش عامل مفعّل: منعرضش «فشل دخول»، بنفتح شاشة التفعيل،
        // وبعد ما يتأكد الكود الجلسة بتبقى aal2 والدخول بيكمّل عادي.
        if (!mounted) return;
        final ok = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const MfaEnrollPage()),
        );
        if (ok != true) {
          await Api.i.logout();
          if (mounted) setState(() => _err = kMfaEnrollRequired);
          return;
        }
      }
      // login() skipped the admin check for the aal1 session; the code just
      // upgraded it, so the rights check runs now against the aal2 token.
      await Api.i.verifyAdmin();
      if (mounted) widget.onDone();
    } catch (e) {
      setState(() => _err = errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (c) => ForgotPasswordDialog(initial: _e.text),
    );
    if (sent == true && mounted) {
      // Same message whether or not the email is registered, so the screen
      // can't be used to find out which emails have an account.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              kResetLinkSentHint)));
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
                Image.asset('assets/images/logo-horizontal.png', height: 96),
                const SizedBox(height: 12),
                const Text(kCloudDashboardTitle,
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(
                  controller: _e,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(labelText: kEmail, border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _p,
                  obscureText: true,
                  textDirection: TextDirection.ltr,
                  onSubmitted: (_) => _go(),
                  decoration: const InputDecoration(labelText: kPassword, border: OutlineInputBorder()),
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
                      : const Text(kSignIn),
                ),
                TextButton(
                  onPressed: _busy ? null : _forgot,
                  child: const Text(kForgotPassword),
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





