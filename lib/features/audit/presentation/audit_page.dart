import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/audit_labels.dart';
import '../domain/audit_repo.dart';
import '../state/audit_cubit.dart';

/// سجل العمليات على المنصة: مين عمل إيه وامتى، مع فلتر متجر.
/// الشاشة بترسم AuditState بس، والنداءات كلها فى AuditCubit.
class AuditPage extends StatelessWidget {
  /// بيتسجّل بـgetIt فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final AuditRepo? repo;
  const AuditPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => AuditCubit(repo: repo),
        child: const _AuditView(),
      );
}

String _rname(List<Map<String, dynamic>> rs, String? id) {
  for (final r in rs) {
    if (r['id'] == id) return '${r['name']}';
  }
  return '';
}

const _actor = {
  'platform_admin': kAuditActorAdmin,
  'restaurant_app': kAuditEntityStoreApp,
  'system': kAuditActorSystem,
  'customer': kAuditActorCustomer,
};

class _AuditView extends StatelessWidget {
  const _AuditView();
  @override
  Widget build(BuildContext context) => BlocBuilder<AuditCubit, AuditState>(
        builder: (context, s) {
          final c = context.read<AuditCubit>();
          return PullToRefresh(
            onRefresh: c.reload,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PageHeader(kNavAudit, actions: [
                RestaurantPicker(restaurants: s.restaurants, value: s.rid, onChanged: c.setRestaurant),
                IconButton(onPressed: c.reload, icon: const Icon(Icons.refresh)),
              ]),
              if (s.rid != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(kAuditSettingsAlwaysShown,
                      style: const TextStyle(fontSize: 11.5, color: kInkSoft, height: 1.5)),
                ),
              Expanded(
                child: Loader<List<Map<String, dynamic>>>(
                  future: s.future,
                  onRetry: c.load,
                  builder: (ls) => ls.isEmpty
                      ? emptyPage(kAuditEmpty)
                      : ListView.separated(
                          padding: pagePad(context, top: 16),
                          itemCount: ls.length + s.older.length + (s.hasMore || s.moreError ? 1 : 0),
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (c, i) {
                            final all = [...ls, ...s.older];
                            if (i == all.length) return _LoadOlder(s: s, onTap: context.read<AuditCubit>().loadOlder, shown: all.length);
                            final l = all[i];
                            return Card(
                              child: ListTile(
                                dense: true,
                                onTap: () => _showDetails(context, l, _rname(s.restaurants, l['restaurant_id'] as String?)),
                                title: fieldLabel(auditActionText('${l['action']}'), '${l['action']}'),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text([
                                      dt(l['created_at']),
                                      _actor['${l['actor_type']}'] ?? '${l['actor_type']}',
                                      _rname(s.restaurants, l['restaurant_id'] as String?),
                                      auditActorShort(l),
                                    ].where((e) => e.isNotEmpty).join('  •  ')),
                                    if (auditDetailsText(l).isNotEmpty)
                                      Text(auditDetailsText(l),
                                          style: const TextStyle(fontSize: 11.5, color: kInkMuted)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ]),
          );
        },
      );
}

class _LoadOlder extends StatelessWidget {
  const _LoadOlder({required this.s, required this.onTap, required this.shown});
  final AuditState s;
  final VoidCallback onTap;
  final int shown;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(children: [
          if (s.moreError)
            Text(kAuditLoadOlderFailed, style: const TextStyle(fontSize: 12, color: kInkSoft)),
          Text('$kAuditShownRows$shown', style: const TextStyle(fontSize: 11.5, color: kInkMuted)),
          const SizedBox(height: AppSpacing.xs),
          s.loadingMore
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : OutlinedButton(onPressed: onTap, child: const Text(kAuditLoadOlder)),
        ]),
      );
}

void _showDetails(BuildContext context, Map<String, dynamic> l, String store) {
  final rows = auditDetailRows(l);
  final head = [
    dt(l['created_at']),
    _actor['${l['actor_type']}'] ?? '${l['actor_type']}',
    auditActorShort(l),
    store,
  ].where((e) => e.isNotEmpty).join('  •  ');
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(auditActionText('${l['action']}')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: SelectionArea(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(head, style: const TextStyle(fontSize: 12, color: kInkSoft)),
              const SizedBox(height: AppSpacing.md),
              if (rows.isEmpty)
                const Text(kAuditNoDetails, style: TextStyle(fontSize: 12.5, color: kInkMuted))
              else
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text('${r.label}: ${r.value}', style: const TextStyle(fontSize: 13, height: 1.5)),
                  ),
            ]),
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(kClose))],
    ),
  );
}
