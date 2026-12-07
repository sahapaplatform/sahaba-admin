import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/password_reset_repo.dart';
import '../state/reset_password_cubit.dart';

/// الشاشة اللى اللينك المبعوت على الإيميل بيفتحها: كلمة سر جديدة.
/// لو الحساب عليه تحقق بخطوتين، السيرفر بيرفض الحفظ من جلسة aal1 وبيطلب كود
/// الـ٦ أرقام — ساعتها الشاشة بتعرض خطوة الكود وتكمّل الحفظ بعدها.
/// الشاشة بترسم ResetPasswordState بس، والنداءات كلها فى ResetPasswordCubit.
class ResetPasswordPage extends StatelessWidget {
  final Map<String, String> recovery;
  final VoidCallback onDone;
  final VoidCallback onCancel;

  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final PasswordResetRepo? repo;
  const ResetPasswordPage({
    super.key,
    required this.recovery,
    required this.onDone,
    required this.onCancel,
    this.repo,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ResetPasswordCubit(accessToken: recovery['access_token'] ?? '', repo: repo),
        child: _ResetPasswordBody(onDone: onDone, onCancel: onCancel),
      );
}

class _ResetPasswordBody extends StatefulWidget {
  final VoidCallback onDone;
  final VoidCallback onCancel;
  const _ResetPasswordBody({required this.onDone, required this.onCancel});

  @override
  State<_ResetPasswordBody> createState() => _ResetPasswordBodyState();
}

class _ResetPasswordBodyState extends State<_ResetPasswordBody> {
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final ok = await context.read<ResetPasswordCubit>().save(_p1.text, _p2.text);
    if (ok && mounted) widget.onDone();
  }

  Future<void> _verify() async {
    final ok = await context.read<ResetPasswordCubit>().submitCode(_code.text);
    if (ok && mounted) {
      widget.onDone();
      return;
    }
    if (mounted) _code.clear();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ResetPasswordCubit, ResetPasswordState>(
        builder: (context, s) => Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(Icons.lock_reset, size: 44, color: kBrand),
                          const SizedBox(height: 8),
                          const Text(kResetPasswordTitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          if (s.needsCode) ...[
                            const Text(kVerifyStep,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            const Text(kResetMfaWhy, textAlign: TextAlign.center),
                            const SizedBox(height: 18),
                            TextField(
                              controller: _code,
                              keyboardType: TextInputType.number,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.center,
                              autofocus: true,
                              maxLength: 6,
                              style: const TextStyle(
                                  fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
                              decoration: const InputDecoration(
                                hintText: '000000',
                                counterText: '',
                                contentPadding: EdgeInsets.symmetric(vertical: 14),
                                border: OutlineInputBorder(),
                              ),
                              onSubmitted: (_) => _verify(),
                            ),
                            if (s.err != null) ...[
                              const SizedBox(height: 4),
                              Text(s.err!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.red.shade700)),
                            ],
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: s.busy ? null : _verify,
                              child: s.busy
                                  ? const SizedBox(
                                      height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Text(kConfirm),
                            ),
                          ] else ...[
                            const Text(kNewPasswordHint, textAlign: TextAlign.center),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _p1,
                              obscureText: true,
                              textDirection: TextDirection.ltr,
                              decoration: const InputDecoration(
                                  labelText: kNewPassword, border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _p2,
                              obscureText: true,
                              textDirection: TextDirection.ltr,
                              onSubmitted: (_) => _go(),
                              decoration: const InputDecoration(
                                  labelText: kConfirmPassword, border: OutlineInputBorder()),
                            ),
                            if (s.err != null) ...[
                              const SizedBox(height: 12),
                              Text(s.err!, style: TextStyle(color: Colors.red.shade700)),
                              if (s.linkDead) const Text(kResetLinkInvalidHint, style: TextStyle(fontSize: 12)),
                            ],
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: s.busy ? null : _go,
                              child: s.busy
                                  ? const SizedBox(
                                      height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Text(kSavePassword),
                            ),
                          ],
                          TextButton(onPressed: s.busy ? null : widget.onCancel, child: const Text(kBackToSignIn)),
                        ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
