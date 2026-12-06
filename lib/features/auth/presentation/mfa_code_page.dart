import 'package:material_ui/material_ui.dart';

import '../../../core/network/api.dart';
import '../../../core/core.dart';

/// Asks for the six digits from the authenticator app after the password.
/// The session stays at aal1 until this succeeds, and the admin API refuses
/// an aal1 token once the account has a verified factor, so this screen is
/// the only way in — not a decoration.
class MfaCodePage extends StatefulWidget {
  final String factorId;
  const MfaCodePage({super.key, required this.factorId});

  @override
  State<MfaCodePage> createState() => _MfaCodePageState();
}

class _MfaCodePageState extends State<MfaCodePage> {
  final _c = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _c.text.trim();
    if (code.length < 6) {
      setState(() => _err = 'اكتب الـ٦ أرقام كلها');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await Api.i.mfaVerify(widget.factorId, code);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _err = errText(e));
      _c.clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 30, 32, 30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('خطوة التحقق',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                    const SizedBox(height: 14),
                    const Text(
                      'افتح تطبيق المصادقة على موبايلك (Google Authenticator) واكتب الـ٦ أرقام اللي ظاهرين دلوقتي.',
                      textAlign: TextAlign.center,
                      style: TextStyle(height: 1.7),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _c,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      autofocus: true,
                      maxLength: 6,
                      style: const TextStyle(fontSize: 26, letterSpacing: 10, fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        hintText: '000000',
                        counterText: '',
                        contentPadding: EdgeInsets.symmetric(vertical: 16),
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    if (_err != null) ...[
                      const SizedBox(height: 8),
                      Text(_err!, textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red.shade700)),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(height: 16, width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('تأكيد'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
