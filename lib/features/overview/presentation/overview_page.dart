import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class OverviewPage extends StatefulWidget {
  final void Function(int) goTo;
  const OverviewPage({super.key, required this.goTo});
  @override
  State<OverviewPage> createState() => _OverviewPageState();
}

class _OverviewPageState extends State<OverviewPage> {
  Future<Map<String, List<Map<String, dynamic>>>>? _f;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _f = () async {
        final r = await Future.wait([
          Api.i.list('restaurants'),
          // الكارت محتاج آخر ٨ طلبات بس، والأرقام بتيجي من عدّاد السيرفر: قبل كده كنا بنسحب
          // ٢٠٠ صف (٤٧ كيلوبايت) على كل تحميل للشاشة ونحسب في المتصفح.
          Api.i.list('orders', query: {'limit': '8', 'compact': '1'}),
          Api.i.list('subscriptions'),
          Api.i.get('orders/counts'),
        ]);
        final counts = (r[3] as Map).cast<String, dynamic>();
        return <String, List<Map<String, dynamic>>>{
          'restaurants': r[0] as List<Map<String, dynamic>>,
          'orders': r[1] as List<Map<String, dynamic>>,
          'subs': r[2] as List<Map<String, dynamic>>,
          'counts': [counts],
        };
      }();
    });
  }

  Widget _cols(BuildContext context, List<Widget> kids) {
    if (isNarrow(context) || MediaQuery.of(context).size.width < 900) {
      return Column(children: [
        for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(height: 14), SizedBox(width: double.infinity, child: kids[i])],
      ]);
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) const SizedBox(width: 14), Expanded(child: kids[i])],
    ]);
  }

  // الكارت المشترك في core/widgets (نفس الشكل اللي كان هنا، اتعمم عشان التقارير المالية تستخدمه)
  Widget _stat(String label, String value, IconData icon, {Color? color, VoidCallback? onTap, String? tip}) =>
      StatCard(label: label, value: value, icon: icon, color: color, onTap: onTap, tip: tip);

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('نظرة عامة', actions: [
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
      ]),
      Expanded(
        child: Loader<Map<String, List<Map<String, dynamic>>>>(
          future: _f,
          onRetry: _load,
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
                      .isAfter(DateTime.tryParse('${cur['ends_at']}') ?? DateTime(2000))) {
                latest[id] = s;
              }
            }
            final soon = <Map<String, dynamic>>[];
            for (final r in rs) {
              final s = latest[r['id']];
              final end = s == null ? null : DateTime.tryParse('${s['ends_at']}');
              if (s == null || end == null || end.difference(now).inDays <= 30) {
                soon.add({'name': '${r['name']}', 'end': end});
              }
            }

            return ListView(padding: pagePad(context, top: 16), children: [
              Wrap(spacing: 14, runSpacing: 14, children: [
                _stat('متاجر شغالة', '$active / ${rs.length}', Icons.storefront,
                    tip: 'المتاجر اللي حالتها شغالة دلوقتي من إجمالي المتاجر المسجلة.',
                    onTap: () => widget.goTo(2)),
                _stat('طلبات جديدة', '$newCount', Icons.notifications_active,
                    color: const Color(0xFF1971C2),
                    tip: 'طلبات لسه مستنية المتجر يقبلها. دوس للذهاب لشاشة الطلبات.',
                    onTap: () => widget.goTo(1)),
                _stat('طلبات النهارده', '$todayCount', Icons.receipt_long,
                    color: const Color(0xFF7048E8),
                    tip: 'كل طلبات النهارده بكل حالاتها. دوس للذهاب لشاشة الطلبات.',
                    onTap: () => widget.goTo(1)),
                _stat('إيراد النهارده', money(revenue), Icons.payments, color: const Color(0xFF2F9E44),
                    tip: 'إجمالي طلبات النهارده (ما عدا الملغي) — رقم تشغيلي سريع. الأرقام المالية المعتمدة في شاشة التقارير المالية.'),
              ]),
              const SizedBox(height: 24),
              _cols(context, [
                DSection('آخر الطلبات', Icons.receipt_long_outlined, [
                  if (os.isEmpty) const Text('مفيش طلبات'),
                  for (final o in os.take(8))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('#${o['order_number']}  ${o['customer_name'] ?? ''}'),
                      subtitle: Text('${dt(o['created_at'])}  •  ${money(o['total'])}'),
                      trailing: StatusChip('${o['status']}'),
                    ),
                ], hint: 'أحدث 8 طلبات على المنصة بالحالة والإجمالي. كروت الطلبات فوق بتوديك لشاشة الطلبات كاملة.'),
                DSection('اشتراكات قربت تخلص أو منتهية', Icons.event_busy_outlined, [
                  if (soon.isEmpty) const Text('كل الاشتراكات سليمة'),
                  for (final s in soon)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.warning_amber, color: Color(0xFFF08C00)),
                      title: Text('${s['name']}'),
                      subtitle: Text(s['end'] == null
                          ? 'مفيش اشتراك'
                          : ((s['end'] as DateTime).isBefore(now)
                              ? 'انتهى ${dOnly(s['end'].toString())}'
                              : 'ينتهي ${dOnly(s['end'].toString())}')),
                    ),
                ], hint: 'المتاجر اللي اشتراكها خلص أو فاضل عليه 30 يوم أو أقل — جدد قبل ما المتجر يقفل استقبال الطلبات.'),
              ]),
            ]);
          },
        ),
      ),
    ]),
    );
  }
}
