import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/overview_repo.dart';
import '../state/overview_cubit.dart';

class OverviewPage extends StatelessWidget {
  final void Function(int) goTo;

  /// بيتبدّل بـfake فى الاختبارات.
  final OverviewRepo? repo;
  const OverviewPage({super.key, required this.goTo, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OverviewCubit(repo: repo),
    child: _OverviewView(goTo),
  );
}

class _OverviewView extends StatelessWidget {
  final void Function(int) goTo;
  const _OverviewView(this.goTo);

  Widget _cols(BuildContext context, List<Widget> kids) {
    if (context.isMobile) {
      return Column(
        children: [
          for (var i = 0; i < kids.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            SizedBox(width: double.infinity, child: kids[i]),
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < kids.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.lg),
          Expanded(child: kids[i]),
        ],
      ],
    );
  }

  // الكارت المشترك في core/widgets (نفس الشكل اللي كان هنا، اتعمم عشان التقارير المالية تستخدمه)
  Widget _stat(
    String label,
    String value,
    IconData icon, {
    Color? color,
    VoidCallback? onTap,
    String? tip,
  }) => StatCard(
    label: label,
    value: value,
    icon: icon,
    color: color,
    onTap: onTap,
    tip: tip,
  );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OverviewCubit>();
    return PullToRefresh(
      onRefresh: cubit.reload,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            kNavOverview,
            actions: [
              IconButton(
                onPressed: cubit.reload,
                icon: const Icon(Icons.refresh),
                tooltip: kRefresh,
              ),
            ],
          ),
          Expanded(
            child: BlocBuilder<OverviewCubit, OverviewState>(
              builder: (context, st) => Loader<Map<String, List<Map<String, dynamic>>>>(
                future: st.data,
                onRetry: cubit.load,
                builder: (d) {
                  final rs = d['restaurants']!;
                  final os = d['orders']!;
                  final subs = d['subs']!;
                  final counts = d['counts']!.first;
                  final now = DateTime.now();
                  final revenue = numOf(counts['today_revenue']);
                  final newCount = numOf(counts['new_count']).toInt();
                  final todayCount = numOf(counts['today_count']).toInt();
                  final active = rs.where((r) => r['is_active'] == true).length;

                  // latest active subscription per restaurant
                  final latest = <String, Map<String, dynamic>>{};
                  for (final s in subs) {
                    final id = s['restaurant_id'] as String;
                    final cur = latest[id];
                    if (cur == null ||
                        (DateTime.tryParse('${s['ends_at']}') ?? DateTime(2000))
                            .isAfter(
                              DateTime.tryParse('${cur['ends_at']}') ??
                                  DateTime(2000),
                            )) {
                      latest[id] = s;
                    }
                  }
                  final soon = <Map<String, dynamic>>[];
                  for (final r in rs) {
                    final s = latest[r['id']];
                    final end = s == null
                        ? null
                        : DateTime.tryParse('${s['ends_at']}');
                    if (s == null ||
                        end == null ||
                        end.difference(now).inDays <= 30) {
                      soon.add({'name': '${r['name']}', 'end': end});
                    }
                  }

                  return ListView(
                    padding: pagePad(context, top: AppSpacing.lg),
                    children: [
                      if (st.failed.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Row(children: [
                            const Icon(Icons.warning_amber_rounded, color: kDanger, size: 18),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text('$kOverviewPartial${st.failed.join('، ')} — جرّب تاني',
                                  style: const TextStyle(color: kDanger)),
                            ),
                          ]),
                        ),
                      ResponsiveGrid(
                        minItemWidth: 240,
                        maxColumns: 4,
                        children: [
                          _stat(
                            kOverviewActiveStores,
                            '$active / ${rs.length}',
                            Icons.storefront,
                            tip: kOverviewActiveStoresTip,
                            onTap: () => goTo(2),
                          ),
                          _stat(
                            kOverviewNewOrders,
                            '$newCount',
                            Icons.notifications_active,
                            color: kInfoBlue,
                            tip: kOverviewNewOrdersTip,
                            onTap: () => goTo(1),
                          ),
                          _stat(
                            kOverviewTodayOrders,
                            '$todayCount',
                            Icons.receipt_long,
                            color: kPurple,
                            tip: kOverviewTodayOrdersAllTip,
                            onTap: () => goTo(1),
                          ),
                          _stat(
                            kOverviewTodayRevenue,
                            money(revenue),
                            Icons.payments,
                            color: kSuccessDeep,
                            tip: kOverviewTodayOrdersTip,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _cols(context, [
                        DSection(
                          kOverviewLatestOrders,
                          Icons.receipt_long_outlined,
                          [
                            if (os.isEmpty) const Text(kNoOrders),
                            for (final o in os.take(8))
                              ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  '#${o['order_number']}  ${o['customer_name'] ?? ''}',
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(dt(o['created_at']), maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis),
                                    Text(money(o['total']), maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                                trailing: StatusChip('${o['status']}'),
                              ),
                          ],
                          hint: kOverviewLatestOrdersTip,
                        ),
                        DSection(kOverviewExpiringSubs, Icons.event_busy_outlined, [
                          if (soon.isEmpty) const Text(kOverviewSubsHealthy),
                          for (final s in soon)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.warning_amber,
                                color: kWarn,
                              ),
                              title: Text('${s['name']}'),
                              subtitle: Text(
                                s['end'] == null
                                    ? kOverviewNoSubscription
                                    : ((s['end'] as DateTime).isBefore(now)
                                          ? 'انتهى ${dOnly(s['end'].toString())}'
                                          : 'ينتهي ${dOnly(s['end'].toString())}'),
                              ),
                            ),
                        ], hint: kOverviewExpiringSubsTip),
                      ]),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
