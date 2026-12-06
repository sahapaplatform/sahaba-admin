import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/network/api.dart';
import '../../../core/core.dart';

/// Turns the second factor on for the signed-in admin: shows the shared
/// secret as a QR code (and as text for anyone who cannot scan it), takes the
/// first six digits back as proof the phone has it, and leaves the account on
/// password + code.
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
  String? _uri;
  String? _onId;
  String? _onName;

  @override
  void initState() {
    super.initState();
    _init();
  }

  /// Already switched on? Show that state instead of asking the auth server
  /// for a second factor it would refuse.
  Future<void> _init() async {
    final on = await Api.i.verifiedFactor();
    if (!mounted) return;
    if (on != null) {
      setState(() {
        _onId = on.id;
        _onName = on.name;
        _busy = false;
      });
      return;
    }
    await _start();
  }

  Future<void> _disable() async {
    final id = _onId;
    if (id == null) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await Api.i.unenrollFactor(id);
      if (!mounted) return;
      setState(() {
        _onId = null;
        _onName = null;
      });
      await _start();
    } catch (e) {
      if (mounted) setState(() => _err = errText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
        _uri = r.uri;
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

  Widget _qr() {
    final uri = _uri;
    if (uri == null) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(14),
      ),
      child: QrImageView(
        data: uri,
        version: QrVersions.auto,
        size: 200,
        backgroundColor: Colors.white,
        padding: EdgeInsets.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التحقق بخطوتين')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 30, 32, 30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: (_onId != null)
                      ? [
                          const Icon(Icons.verified_user, size: 48),
                          const SizedBox(height: 14),
                          const Text('التحقق بخطوتين مفعّل',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          const SizedBox(height: 10),
                          Text(
                            'الحساب ده محمى بكلمة السر + كود من تطبيق المصادقة'
                            '${_onName != null && _onName!.isNotEmpty ? ' (${_onName!})' : ''}.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(height: 1.7),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'لو عايز تفعّله من جديد (موبايل جديد مثلاً)، عطّله الأول وبعدها سجّل عامل جديد.',
                            textAlign: TextAlign.center,
                            style: TextStyle(height: 1.7, color: Colors.grey.shade700),
                          ),
                          if (_err != null) ...[
                            const SizedBox(height: 10),
                            Text(_err!,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.red.shade700, height: 1.6)),
                          ],
                          const SizedBox(height: 24),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(46)),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('تمام'),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: _busy ? null : _disable,
                            child: const Text('تعطيل التحقق بخطوتين'),
                          ),
                          const SizedBox(height: 10),
                        ]
                      : _done
                      ? [
                          const Icon(Icons.check_circle, size: 48),
                          const SizedBox(height: 14),
                          const Text('التحقق بخطوتين اتفعّل',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          const SizedBox(height: 10),
                          const Text(
                            'من هنا ورايح، الدخول على اللوحة هيبقى كلمة السر + الكود اللي في تطبيق المصادقة.',
                            textAlign: TextAlign.center,
                            style: TextStyle(height: 1.7),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(46)),
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('تمام'),
                          ),
                          const SizedBox(height: 10),
                        ]
                      : [
                          const Text('١) افتح Google Authenticator على موبايلك.',
                              style: TextStyle(fontWeight: FontWeight.bold, height: 1.6)),
                          const SizedBox(height: 12),
                          const Text('٢) اختار «إضافة حساب» ثم «امسح كود QR» وصوّر الكود ده:',
                              style: TextStyle(height: 1.6)),
                          const SizedBox(height: 18),
                          Center(child: _qr()),
                          const SizedBox(height: 18),
                          Text(
                            'مش عارف تصوّره؟ اختار «إدخال مفتاح الإعداد» واكتب المفتاح ده:',
                            textAlign: TextAlign.center,
                            style: TextStyle(height: 1.6, color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: SelectableText(
                              _secret ?? (_busy ? '...' : '—'),
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 15,
                                  letterSpacing: 1.2,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text('٣) اكتب الـ٦ أرقام اللي هيظهرلك عشان نتأكد إن الإعداد مظبوط:',
                              style: TextStyle(height: 1.6)),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _c,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.center,
                            maxLength: 6,
                            style: const TextStyle(
                                fontSize: 26, letterSpacing: 10, fontWeight: FontWeight.bold),
                            decoration: const InputDecoration(
                                hintText: '000000',
                                counterText: '',
                                contentPadding: EdgeInsets.symmetric(vertical: 16),
                                border: OutlineInputBorder()),
                            onSubmitted: (_) => _confirm(),
                          ),
                          if (_err != null) ...[
                            const SizedBox(height: 10),
                            Text(_err!,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.red.shade700, height: 1.6)),
                          ],
                          const SizedBox(height: 22),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(46)),
                            onPressed: (_busy || _secret == null) ? null : _confirm,
                            child: _busy
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2))
                                : const Text('تأكيد وتفعيل'),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: _busy ? null : _cancel,
                            child: const Text('إلغاء'),
                          ),
                          const SizedBox(height: 10),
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
