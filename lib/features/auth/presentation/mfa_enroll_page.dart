import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/core.dart';
import '../domain/mfa_repo.dart';
import '../state/mfa_enroll_cubit.dart';

/// Turns the second factor on for the signed-in admin: shows the shared
/// secret as a QR code (and as text for anyone who cannot scan it), takes the
/// first six digits back as proof the phone has it, and leaves the account on
/// password + code.
/// الصفحة بترسم MfaEnrollState بس، والنداءات كلها فى MfaEnrollCubit.
class MfaEnrollPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final MfaRepo? repo;
  const MfaEnrollPage({this.repo, super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => MfaEnrollCubit(repo: repo)..init(),
        child: const _MfaEnrollBody(),
      );
}

class _MfaEnrollBody extends StatefulWidget {
  const _MfaEnrollBody();

  @override
  State<_MfaEnrollBody> createState() => _MfaEnrollBodyState();
}

class _MfaEnrollBodyState extends State<_MfaEnrollBody> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final c = context.read<MfaEnrollCubit>();
    final (ok, clear) = await c.confirm(_c.text.trim());
    if (clear) _c.clear();
    if (!ok) return;
  }

  Future<void> _cancel() async {
    final c = context.read<MfaEnrollCubit>();
    final done = await c.cancel();
    if (!mounted) return;
    Navigator.pop(context, done);
  }

  Widget _qr(MfaEnrollState s) {
    final uri = s.uri;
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
  Widget build(BuildContext context) => BlocBuilder<MfaEnrollCubit, MfaEnrollState>(
        builder: (context, s) {
          final c = context.read<MfaEnrollCubit>();
          return Scaffold(
            appBar: AppBar(title: const Text(kShellMfa)),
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
                        children: (s.onId != null)
                            ? [
                                const Icon(Icons.verified_user, size: 48),
                                const SizedBox(height: 14),
                                const Text(kTwoFactorEnabled,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                const SizedBox(height: 10),
                                Text(
                                  kTwoFactorProtected +
                                      '${s.onName != null && s.onName!.isNotEmpty ? ' (${s.onName!})' : ''}.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(height: 1.7),
                                ),
                                const SizedBox(height: 10),
                                Text(kTwoFactorReEnrollHint,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(height: 1.7, color: Colors.grey.shade700)),
                                if (s.err != null) ...[
                                  const SizedBox(height: 10),
                                  Text(s.err!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.red.shade700, height: 1.6)),
                                ],
                                const SizedBox(height: 24),
                                FilledButton(
                                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text(kOk),
                                ),
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: s.busy ? null : c.disable,
                                  child: const Text(kDisableTwoFactor),
                                ),
                                const SizedBox(height: 10),
                              ]
                            : s.done
                                ? [
                                    const Icon(Icons.check_circle, size: 48),
                                    const SizedBox(height: 14),
                                    const Text(kTwoFactorActivated,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                                    const SizedBox(height: 10),
                                    const Text(kTwoFactorFutureHint,
                                        textAlign: TextAlign.center, style: TextStyle(height: 1.7)),
                                    const SizedBox(height: 24),
                                    FilledButton(
                                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text(kOk),
                                    ),
                                    const SizedBox(height: 10),
                                  ]
                                : [
                                    const Text(kEnrollStep1,
                                        style: TextStyle(fontWeight: FontWeight.bold, height: 1.6)),
                                    const SizedBox(height: 12),
                                    const Text(kEnrollStep2, style: TextStyle(height: 1.6)),
                                    const SizedBox(height: 18),
                                    Center(child: _qr(s)),
                                    const SizedBox(height: 18),
                                    Text(kEnrollManualKey,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(height: 1.6, color: Colors.grey.shade700)),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        border: Border.all(color: Colors.grey.shade300),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: SelectableText(
                                        s.secret ?? (s.busy ? '...' : '—'),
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
                                    const Text(kEnrollStep3, style: TextStyle(height: 1.6)),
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
                                    if (s.err != null) ...[
                                      const SizedBox(height: 10),
                                      Text(s.err!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.red.shade700, height: 1.6)),
                                    ],
                                    const SizedBox(height: 22),
                                    FilledButton(
                                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                                      onPressed: (s.busy || s.secret == null) ? null : _confirm,
                                      child: s.busy
                                          ? const SizedBox(
                                              height: 18,
                                              width: 18,
                                              child: CircularProgressIndicator(strokeWidth: 2))
                                          : const Text(kConfirmAndEnable),
                                    ),
                                    const SizedBox(height: 6),
                                    TextButton(
                                      onPressed: s.busy ? null : _cancel,
                                      child: const Text(kAuditActionCancel),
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
        },
      );
}
