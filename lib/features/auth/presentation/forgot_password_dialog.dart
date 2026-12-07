import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../state/forgot_password_cubit.dart';

/// حوار نسيت كلمة السر: بيرسم ForgotPasswordState بس، والإرسال والعدّاد فى الكوبيت.
class ForgotPasswordDialog extends StatelessWidget {
  final String initial;
  const ForgotPasswordDialog({this.initial = '', super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ForgotPasswordCubit(),
        child: _ForgotPasswordBody(initial: initial),
      );
}

class _ForgotPasswordBody extends StatefulWidget {
  final String initial;
  const _ForgotPasswordBody({required this.initial});

  @override
  State<_ForgotPasswordBody> createState() => _ForgotPasswordBodyState();
}

class _ForgotPasswordBodyState extends State<_ForgotPasswordBody> {
  late final TextEditingController _e = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _e.dispose();
    super.dispose();
  }

  void _send() => context.read<ForgotPasswordCubit>().send(_e.text.trim());

  @override
  Widget build(BuildContext context) => BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
        builder: (context, s) => AlertDialog(
          title: const Text(kForgotPassword, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (!s.sent) ...[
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
              Text('بعتنالك لينك على ${s.sentTo}. اللينك صالح لمدة ساعة.'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  border: Border.all(color: Colors.amber.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(kEmailNotReceivedHint, style: TextStyle(fontSize: 13)),
              ),
            ],
            if (s.err != null) ...[
              const SizedBox(height: 8),
              Text(s.err!, style: TextStyle(color: Colors.red.shade700)),
            ],
          ]),
          actions: s.sent
              ? [
                  TextButton(
                    onPressed: s.busy ? null : () => Navigator.pop(context, true),
                    child: const Text(kOk),
                  ),
                  FilledButton(
                    onPressed: (s.busy || s.left > 0) ? null : _send,
                    child: s.busy
                        ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(s.left > 0 ? 'إرسال تاني بعد ${s.left} ث' : kResend),
                  ),
                ]
              : [
                  TextButton(onPressed: s.busy ? null : () => Navigator.pop(context), child: const Text(kAuditActionCancel)),
                  FilledButton(
                    onPressed: s.busy ? null : _send,
                    child: s.busy
                        ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text(kSendLink),
                  ),
                ],
        ),
      );
}
