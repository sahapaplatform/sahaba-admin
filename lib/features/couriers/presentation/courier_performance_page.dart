import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/courier_performance_repo.dart';
import '../state/courier_performance_cubit.dart';

/// شاشة "أداء المناديب" (للأدمن بس): لكل مندوب في الفترة المختارة عدد الطلبات المسلّمة والفاشلة والملغية،
/// متوسط الوقت للوصول للمتجر ومن الاستلام للعميل، وإجمالي الأجر. بتتحسب من جدول الطلبات مباشرة.
/// الداتا: GET admin/courier-performance?from=YYYY-MM-DD&to=YYYY-MM-DD (أيام بتوقيت القاهرة، الاتنين داخلين).
class CourierPerformancePage extends StatelessWidget {
  /// بيتبدّل بـfake فى الاختبارات.
  final CourierPerformanceRepo? repo;
  const CourierPerformancePage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CourierPerformanceCubit(repo: repo),
    child: const _CourierPerformanceView(),
  );
}

class _CourierPerformanceView extends StatelessWidget {
  const _CourierPerformanceView();

  static String _min(dynamic v) => v == null ? '-' : '$v د';

  Widget _stat(String label, String value, {Color? color}) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.lg, top: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: AppText.sizeXxs, color: kInkSoft),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: AppText.sizeLg,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    ),
  );

  Widget _card(Map<String, dynamic> k) {
    final delivered = (k['delivered'] as num).toInt();
    final failed = (k['failed'] as num).toInt();
    final done = delivered + failed;
    final rate = done == 0 ? '-' : '${(delivered * 100 / done).round()}%';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '#${k['courier_number']}  ${k['name']}${k['is_active'] == false ? kSuspendedSuffix : ''}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: AppText.sizeLg,
              ),
            ),
            Wrap(
              children: [
                _stat(kAssigned, '${k['assigned']}'),
                _stat(kDelivered, '$delivered', color: kSuccessText),
                _stat(
                  kFailed,
                  '$failed',
                  color: failed > 0 ? kDanger : null,
                ),
                _stat(kCancelled, '${k['cancelled']}'),
                _stat(kSuccessRate, rate),
                _stat(kAvgStoreArrival, _min(k['avg_to_store_min'])),
                _stat(kAvgCustomerPickup, _min(k['avg_delivery_min'])),
                _stat(kCourierTotalPay, '${k['earnings']} ج.م'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CourierPerformanceCubit>();
    final days = context.select((CourierPerformanceCubit c) => c.state.days);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          kNavCourierPerformance,
          actions: [
            IconButton(onPressed: cubit.load, icon: const Icon(Icons.refresh)),
          ],
        ),
        Padding(
          padding: pagePad(context, top: 0),
          child: Wrap(
            spacing: 8,
            children: [
              for (final d in const [1, 7, 30])
                ChoiceChip(
                  label: Text(d == 1 ? kToday : 'آخر $d يوم'),
                  selected: days == d,
                  onSelected: (_) => cubit.setDays(d),
                ),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<CourierPerformanceCubit, CourierPerformanceState>(
            builder: (context, st) => Loader<dynamic>(
              future: st.data,
              onRetry: cubit.load,
              builder: (j) {
                final rows = ((j as Map)['couriers'] as List)
                    .cast<Map<String, dynamic>>();
                if (rows.isEmpty) return emptyState(kCouriersEmpty);
                return ListView(
                  padding: pagePad(context, top: 8),
                  children: [
                    for (final r in rows) _card(r),
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      child: Text(
                        kCourierPerformanceTip,
                        style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
