import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/plans_repo.dart';
import '../state/plans_cubit.dart';
import 'billing_labels.dart';
import 'plan_form.dart';

class PlansPage extends StatelessWidget {
  /// بيتبدّل بـfake فى الاختبارات.
  final PlansRepo? repo;
  const PlansPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PlansCubit(repo: repo),
    child: const _PlansView(),
  );
}

class _PlansView extends StatelessWidget {
  const _PlansView();

  Future<void> _edit(BuildContext context, Map<String, dynamic>? p) async {
    final cubit = context.read<PlansCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => PlanForm(p),
    );
    if (ok == true) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlansCubit>();
    return PullToRefresh(
      onRefresh: cubit.reload,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            kPlansTitle,
            actions: [
              IconButton(
                onPressed: cubit.reload,
                icon: const Icon(Icons.refresh),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.icon(
                onPressed: () => _edit(context, null),
                icon: const Icon(Icons.add),
                label: const Text(kPlanNewLegacy),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: HelpText(kPlansPageTip),
          ),
          Expanded(
            child: BlocBuilder<PlansCubit, PlansState>(
              builder: (context, st) => Loader<List<Map<String, dynamic>>>(
                future: st.plans,
                onRetry: cubit.load,
                builder: (ps) => ps.isEmpty
                    ? emptyPage(kPlansEmpty)
                    : ListView(
                        padding: pagePad(context, top: 16),
                        children: [
                          for (final p in ps)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Card(
                                child: ResTile(
                                  title: Text(
                                    '${p['name']}  •  ${kBillingTypes[p['billing_type']] ?? ''}${p['is_active'] == true ? '' : kStoppedSuffix}',
                                  ),
                                  subtitle: Text(planTerms(p)),
                                  leading: Icon(
                                    Icons.workspace_premium,
                                    color: p['is_active'] == true
                                        ? kBrand
                                        : kInkMuted,
                                  ),
                                  actions: [
                                    IconButton(
                                      onPressed: () => _edit(context, p),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
