import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import 'mfa_code_page.dart';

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
      await Api.i.login(_e.text, _p.text);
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
          if (mounted) setState(() => _err = 'لازم كود التحقق عشان تكمّل');
          return;
        }
        // login() skipped the admin check for the aal1 session; the code just
        // upgraded it, so the rights check runs now against the aal2 token.
        await Api.i.verifyAdmin();
      }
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
      builder: (c) => _ForgotDialog(initial: _e.text),
    );
    if (sent == true && mounted) {
      // Same message whether or not the email is registered, so the screen
      // can't be used to find out which emails have an account.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'لو الإيميل ده مسجل عندنا، هيوصلك لينك تعيّن بيه كلمة سر جديدة خلال دقيقة. لو مش لاقيه: تاب التحديثات أو البريد العشوائى.')));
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
                const Text('لوحة تحكم سحابة',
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
  bool _sent = false;
  String _sentTo = '';
  int _left = 0;
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    _e.dispose();
    super.dispose();
  }

  /// Supabase silently drops repeat requests for the same address, so the
  /// screen holds the button for a minute instead of letting the user fire
  /// again into a void.
  void _startCooldown() {
    _t?.cancel();
    setState(() => _left = 60);
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _left = _left > 0 ? _left - 1 : 0);
      if (_left == 0) t.cancel();
    });
  }

  Future<void> _send() async {
    if (_left > 0) return;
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
      if (!mounted) return;
      setState(() {
        _sent = true;
        _sentTo = mail;
      });
      _startCooldown();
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
        if (!_sent) ...[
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
        ] else ...[
          Text('بعتنالك لينك على $_sentTo. اللينك صالح لمدة ساعة.'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              border: Border.all(color: Colors.amber.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'مش لاقي الإيميل في الصندوق؟ بص في تاب «التحديثات» وفي «البريد العشوائى» — Gmail بيحط إيميلات الحساب هناك ساعات.',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
        if (_err != null) ...[
          const SizedBox(height: 8),
          Text(_err!, style: TextStyle(color: Colors.red.shade700)),
        ],
      ]),
      actions: _sent
          ? [
              TextButton(
                onPressed: _busy ? null : () => Navigator.pop(context, true),
                child: const Text('تمام'),
              ),
              FilledButton(
                onPressed: (_busy || _left > 0) ? null : _send,
                child: _busy
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_left > 0 ? 'إرسال تاني بعد $_left ث' : 'إرسال تاني'),
              ),
            ]
          : [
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

