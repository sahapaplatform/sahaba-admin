import 'package:material_ui/material_ui.dart';

import '../../../core/network/api.dart';
import '../../../core/core.dart';

/// Turns the second factor on for the signed-in admin: shows the shared
/// secret once, takes the first six digits back as proof the phone has it,
/// and leaves the account on password + code.
///
/// The secret is not a QR: the admin app carries no SVG renderer, and typing
/// the key into the authenticator app by hand does the same job.
class MfaEnrollPage extends StatefulWidget {
  const MfaEnrollPage({super.key});

  @override
  State<MfaEnrollPage> createState() => _MfaEnrollPageState();
}

class _MfaEnrollPageState extends State<MfaEnrollPage> {
  final _c = TextEditingController();
  bool _busy = true;
  bool _done = false;
  String? _err;
  String? _factorId;
  String? _secret;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final r = await Api.i.enrollTotp();
      if (!mounted) return;
      setState(() {
        _factorId = r.id;
        _secret = r.secret;
      });
    } catch (e) {
      if (mounted) setState(() => _err = errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    final id = _factorId;
    if (id == null) return;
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
      await Api.i.mfaVerify(id, code);
      if (!mounted) return;
      setState(() => _done = true);
    } catch (e) {
      if (mounted) {
        setState(() => _err = errText(e));
        _c.clear();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    final id = _factorId;
    // Leaving halfway would keep a half-enrolled factor on the account.
    if (id != null && !_done) {
      try {
        await Api.i.unenrollFactor(id);
      } catch (_) {}
    }
    if (mounted) Navigator.pop(context, _done);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التحقق بخطوتين')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _done
                      ? [
                          const Icon(Icons.check_circle, size: 44),
                          const SizedBox(height: 12),
                          const Text('التحقق بخطوتين اتفعّل',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 8),
                          const Text(
                            'من هنا ورايح، الدخول على اللوحة هيبقى كلمة السر + الكود اللي في تطبيق المصادقة.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('تمام'),
                          ),
                        ]
                      : [
                          const Text('١) افتح Google Authenticator على موبايلك.',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          const Text('٢) اختار «إضافة حساب» ثم «إدخال مفتاح الإعداد» واكتب الاسم والمفتاح ده:'),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SelectableText(
                              _secret ?? (_busy ? '...' : '—'),
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 16,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text('٣) اكتب الـ٦ أرقام اللي هيظهرلك عشان نتأكد إن الإعداد مظبوط:'),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _c,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.center,
                            maxLength: 6,
                            style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                            decoration: const InputDecoration(
                                hintText: '000000', counterText: '', border: OutlineInputBorder()),
                            onSubmitted: (_) => _confirm(),
                          ),
                          if (_err != null) ...[
                            const SizedBox(height: 8),
                            Text(_err!, style: TextStyle(color: Colors.red.shade700)),
                          ],
                          const SizedBox(height: 14),
                          FilledButton(
                            onPressed: (_busy || _secret == null) ? null : _confirm,
                            child: _busy
                                ? const SizedBox(height: 16, width: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2))
                                : const Text('تأكيد وتفعيل'),
                          ),
                          TextButton(
                            onPressed: _busy ? null : _cancel,
                            child: const Text('إلغاء'),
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
