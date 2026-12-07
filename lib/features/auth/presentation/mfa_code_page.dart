import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/mfa_repo.dart';
import '../state/mfa_code_cubit.dart';

/// Asks for the six digits from the authenticator app after the password.
/// The session stays at aal1 until this succeeds, and the admin API refuses
/// an aal1 token once the account has a verified factor, so this screen is
/// the only way in — not a decoration.
/// الصفحة بترسم MfaCodeState بس، والنداءات كلها فى MfaCodeCubit.
class MfaCodePage extends StatelessWidget {
  final String factorId;

  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final MfaRepo? repo;
  const MfaCodePage({super.key, required this.factorId, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => MfaCodeCubit(factorId, repo: repo),
        child: const _MfaCodeBody(),
      );
}

class _MfaCodeBody extends StatefulWidget {
  const _MfaCodeBody();

  @override
  State<_MfaCodeBody> createState() => _MfaCodeBodyState();
}

class _MfaCodeBodyState extends State<_MfaCodeBody> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final (ok, clear) = await context.read<MfaCodeCubit>().submit(_c.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
      return;
    }
    if (clear) _c.clear();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<MfaCodeCubit, MfaCodeState>(
        builder: (context, s) => Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.xxl, AppSpacing.xxl, AppSpacing.xxl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(kVerifyStep,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppText.size2xl)),
                        const SizedBox(height: AppSpacing.lg),
                        const Text(
                          kMfaCodeHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(height: 1.7),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        TextField(
                          controller: _c,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.center,
                          autofocus: true,
                          maxLength: 6,
                          style: const TextStyle(fontSize: AppText.size3xl, letterSpacing: 10, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(
                            hintText: '000000',
                            counterText: '',
                            contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _submit(),
                        ),
                        if (s.err != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(s.err!, textAlign: TextAlign.center, style: TextStyle(color: kDanger)),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                          onPressed: s.busy ? null : _submit,
                          child: s.busy
                              ? const SizedBox(
                                  height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text(kConfirm),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
