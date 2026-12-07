import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class ForgotPasswordDialog extends StatefulWidget {
  final String initial;
  const ForgotPasswordDialog({this.initial = ''});
  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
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
      setState(() => _err = kEnterValidEmail);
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
      title: const Text(kForgotPassword, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!_sent) ...[
          const Text(kResetLinkInfo),
          const SizedBox(height: 12),
          TextField(
            controller: _e,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            autofocus: true,
            onSubmitted: (_) => _send(),
            decoration: const InputDecoration(labelText: kEmail, border: OutlineInputBorder()),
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
              kEmailNotReceivedHint,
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
                child: const Text(kOk),
              ),
              FilledButton(
                onPressed: (_busy || _left > 0) ? null : _send,
                child: _busy
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_left > 0 ? 'إرسال تاني بعد $_left ث' : kResend),
              ),
            ]
          : [
              TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text(kAuditActionCancel)),
              FilledButton(
                onPressed: _busy ? null : _send,
                child: _busy
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text(kSendLink),
              ),
            ],
    );
  }
}
