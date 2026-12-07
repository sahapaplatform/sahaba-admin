import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/blocked_phones_repo.dart';
import '../state/blocked_phones_cubit.dart';

/// List of every blocked number (optionally for one restaurant) with an unblock action.
class BlockedPhonesDialog extends StatelessWidget {
  final List<Map<String, dynamic>> restaurants;
  final String? restaurantId;

  /// بيتبدّل بـfake فى الاختبارات.
  final BlockedPhonesRepo? repo;
  const BlockedPhonesDialog({
    super.key,
    required this.restaurants,
    this.restaurantId,
    this.repo,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => BlockedPhonesCubit(restaurantId: restaurantId, repo: repo),
    child: _BlockedPhonesView(restaurants),
  );
}

class _BlockedPhonesView extends StatelessWidget {
  final List<Map<String, dynamic>> restaurants;
  const _BlockedPhonesView(this.restaurants);

  String _rname(dynamic id) {
    for (final r in restaurants) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  Future<void> _unblock(BuildContext context, Map<String, dynamic> b) async {
    final r = await context.read<BlockedPhonesCubit>().unblock(b);
    if (context.mounted) toast(context, r.$1, error: r.$2);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(blockedPhonesTitle),
      content: SizedBox(
        width: AppSizes.dialogMd,
        child: BlocBuilder<BlockedPhonesCubit, BlockedPhonesState>(
          builder: (context, st) => Loader<List<Map<String, dynamic>>>(
            future: st.rows,
            onRetry: context.read<BlockedPhonesCubit>().load,
            builder: (rows) {
              if (rows.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Text(blockedPhonesEmpty),
                );
              }
              return ListView(
                shrinkWrap: true,
                children: [
                  for (final b in rows)
                    ListTile(
                      title: SelectableText('${b['phone']}'),
                      subtitle: Text(
                        [
                          _rname(b['restaurant_id']),
                          dt(b['created_at']),
                        ].where((e) => e.isNotEmpty).join('  •  '),
                      ),
                      trailing: TextButton(
                        onPressed: () => _unblock(context, b),
                        child: const Text(unblockPhoneBtn),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(kClose),
        ),
      ],
    );
  }
}
