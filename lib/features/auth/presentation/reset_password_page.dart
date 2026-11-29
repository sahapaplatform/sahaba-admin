import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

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

