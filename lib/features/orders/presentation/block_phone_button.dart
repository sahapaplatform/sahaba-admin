import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../domain/block_phone_repo.dart';
import '../state/block_phone_cubit.dart';

/// Block / unblock button for one order's phone number, shown inside the order dialog.
/// الويدجت بيرسم BlockPhoneState بس، والقراءة والحجب فى BlockPhoneCubit.
class BlockPhoneButton extends StatelessWidget {
  final String restaurantId;
  final String phone;
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final BlockPhoneRepo? repo;
  const BlockPhoneButton({super.key, required this.restaurantId, required this.phone, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => BlockPhoneCubit(restaurantId, phone, repo: repo)..init(),
        child: const _BlockPhoneView(),
      );
}

class _BlockPhoneView extends StatelessWidget {
  const _BlockPhoneView();

  @override
  Widget build(BuildContext context) => BlocBuilder<BlockPhoneCubit, BlockPhoneState>(
        builder: (context, s) {
          final c = context.read<BlockPhoneCubit>();
          if (!s.loaded || !RegExp(r'^01[0-9]{9}$').hasMatch(c.phone)) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: s.busy
                      ? null
                      : () async {
                          final r = await c.toggle();
                          if (r == null || !context.mounted) return;
                          toast(context, r.$1, error: r.$2);
                        },
                  icon: Icon(s.blocked ? Icons.lock_open : Icons.block, size: 18),
                  label: Text(s.blocked ? unblockPhoneBtn : blockPhoneBtn),
                  style: OutlinedButton.styleFrom(foregroundColor: s.blocked ? null : kDanger),
                ),
              ),
              if (s.confirm) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: kDangerSoft, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text(blockPhoneConfirm),
                    const SizedBox(height: AppSpacing.sm),
                    Row(children: [
                      TextButton(onPressed: c.cancelConfirm, child: const Text(kBack)),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton(
                          onPressed: s.busy
                              ? null
                              : () async {
                                  final r = await c.toggle();
                                  if (r == null || !context.mounted) return;
                                  toast(context, r.$1, error: r.$2);
                                },
                          style: FilledButton.styleFrom(backgroundColor: kDanger),
                          child: const Text(blockPhoneTitle)),
                    ]),
                  ]),
                ),
              ],
            ]),
          );
        },
      );
}
