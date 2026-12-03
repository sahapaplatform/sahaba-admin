import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// شاشة "أداء المناديب" (للأدمن بس): لكل مندوب في الفترة المختارة عدد الطلبات المسلّمة والفاشلة والملغية،
/// متوسط الوقت للوصول للمتجر ومن الاستلام للعميل، وإجمالي الأجر. بتتحسب من جدول الطلبات مباشرة.
/// الداتا: GET admin/courier-performance?from=YYYY-MM-DD&to=YYYY-MM-DD (أيام بتوقيت القاهرة، الاتنين داخلين).
class CourierPerformancePage extends StatefulWidget {
  const CourierPerformancePage({super.key});
  @override
  State<CourierPerformancePage> createState() => _CourierPerformancePageState();
}

class _CourierPerformancePageState extends State<CourierPerformancePage> {
  Future<dynamic>? _f;
  int _days = 7;

  @override
  void initState() {
    super.initState();
    _load();
  }

  static String _d(DateTime t) => '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  void _load() {
    // اليوم بتوقيت القاهرة (UTC+2 ثابت في الحساب ده كفاية لتحديد اليوم)
    final today = DateTime.now().toUtc().add(const Duration(hours: 2));
    final from = today.subtract(Duration(days: _days - 1));
    setState(() => _f = Api.i.get('courier-performance', query: {'from': _d(from), 'to': _d(today)}));
  }

  static String _min(dynamic v) => v == null ? '-' : '$v د';

  Widget _stat(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.only(left: 18, top: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
        ]),
      );

  Widget _card(Map<String, dynamic> k) {
    final delivered = (k['delivered'] as num).toInt();
    final failed = (k['failed'] as num).toInt();
    final done = delivered + failed;
    final rate = done == 0 ? '-' : '${(delivered * 100 / done).round()}%';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('#${k['courier_number']}  ${k['name']}${k['is_active'] == false ? '  (موقوف)' : ''}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          Wrap(children: [
            _stat('اتسندله', '${k['assigned']}'),
            _stat('سلّم', '$delivered', color: Colors.green.shade700),
            _stat('فشل', '$failed', color: failed > 0 ? Colors.red.shade700 : null),
            _stat('اتلغى', '${k['cancelled']}'),
            _stat('نسبة النجاح', rate),
            _stat('متوسط الوصول للمتجر', _min(k['avg_to_store_min'])),
            _stat('متوسط الاستلام للعميل', _min(k['avg_delivery_min'])),
            _stat('إجمالي الأجر', '${k['earnings']} ج.م'),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('أداء المناديب', actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      Padding(
        padding: pagePad(context, top: 0),
        child: Wrap(spacing: 8, children: [
          for (final d in const [1, 7, 30])
            ChoiceChip(
              label: Text(d == 1 ? 'النهاردة' : 'آخر $d يوم'),
              selected: _days == d,
              onSelected: (_) {
                _days = d;
                _load();
              },
            ),
        ]),
      ),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final rows = ((j as Map)['couriers'] as List).cast<Map<String, dynamic>>();
            if (rows.isEmpty) return emptyState('مفيش مناديب لسه.');
            return ListView(padding: pagePad(context, top: 8), children: [
              for (final r in rows) _card(r),
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text('الأرقام من الطلبات اللي اتسندت للمندوب في الفترة دي. الطلب اللي اتنقل لمندوب تاني بيتحسب على المندوب الأخير. مفيش تقييم من العملاء لسه.',
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ),
            ]);
          },
        ),
      ),
    ]);
  }
}
