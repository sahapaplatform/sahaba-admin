// نسخة من شاشة أداء المناديب قبل الـrefactor — عشان صورة «قبل». التغييرات: setState بلوك، والـApi فيك.
import 'package:material_ui/material_ui.dart';

import 'package:sahaba_admin/core/core.dart';

/// شاشة "أداء المناديب" (للأدمن بس): لكل مندوب في الفترة المختارة عدد الطلبات المسلّمة والفاشلة والملغية،
/// متوسط الوقت للوصول للمتجر ومن الاستلام للعميل، وإجمالي الأجر. بتتحسب من جدول الطلبات مباشرة.
/// الداتا: GET admin/courier-performance?from=YYYY-MM-DD&to=YYYY-MM-DD (أيام بتوقيت القاهرة، الاتنين داخلين).
final beforeApi = _BeforeApi();

class _BeforeApi {
  Future<dynamic> get(String path, {Map<String, String>? query}) async => {'couriers': kPerfSample};
}

const kPerfSample = [
  {'courier_number': 12, 'name': 'أحمد سامي', 'is_active': true, 'assigned': 40, 'delivered': 34, 'failed': 3, 'cancelled': 3, 'avg_to_store_min': 9, 'avg_delivery_min': 21, 'earnings': 1280},
  {'courier_number': 15, 'name': 'كريم حسن', 'is_active': false, 'assigned': 10, 'delivered': 10, 'failed': 0, 'cancelled': 0, 'avg_to_store_min': null, 'avg_delivery_min': 18, 'earnings': 400},
];

class OldCourierPerformancePage extends StatefulWidget {
  const OldCourierPerformancePage({super.key});
  @override
  State<OldCourierPerformancePage> createState() => _OldCourierPerformancePageState();
}

class _OldCourierPerformancePageState extends State<OldCourierPerformancePage> {
  Future<dynamic>? _f;
  int _days = 7;

  @override
  void initState() {
    super.initState();
    _load();
  }

  static String _d(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  void _load() {
    // اليوم بتوقيت القاهرة (UTC+2 ثابت في الحساب ده كفاية لتحديد اليوم)
    final today = DateTime.now().toUtc().add(const Duration(hours: 2));
    final from = today.subtract(Duration(days: _days - 1));
    setState(() {
      _f = beforeApi.get(
        'courier-performance',
        query: {'from': _d(from), 'to': _d(today)},
      );
    });
  }

  static String _min(dynamic v) => v == null ? '-' : '$v د';

  Widget _stat(String label, String value, {Color? color}) => Padding(
    padding: const EdgeInsets.only(left: 18, top: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: Colors.black54),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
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
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '#${k['courier_number']}  ${k['name']}${k['is_active'] == false ? kSuspendedSuffix : ''}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
              ),
            ),
            Wrap(
              children: [
                _stat(kAssigned, '${k['assigned']}'),
                _stat(kDelivered, '$delivered', color: Colors.green.shade700),
                _stat(
                  kFailed,
                  '$failed',
                  color: failed > 0 ? Colors.red.shade700 : null,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          kNavCourierPerformance,
          actions: [
            IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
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
                  selected: _days == d,
                  onSelected: (_) {
                    _days = d;
                    _load();
                  },
                ),
            ],
          ),
        ),
        Expanded(
          child: Loader<dynamic>(
            future: _f,
            onRetry: _load,
            builder: (j) {
              final rows = ((j as Map)['couriers'] as List)
                  .cast<Map<String, dynamic>>();
              if (rows.isEmpty) return emptyState(kCouriersEmpty);
              return ListView(
                padding: pagePad(context, top: 8),
                children: [
                  for (final r in rows) _card(r),
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      kCourierPerformanceTip,
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
