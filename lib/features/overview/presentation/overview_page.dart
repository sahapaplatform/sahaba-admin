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
          Api.i.list('orders', query: {'limit': '200', 'compact': '1'}),
          Api.i.list('subscriptions'),
        ]);
        return {'restaurants': r[0], 'orders': r[1], 'subs': r[2]};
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

  Widget _stat(String label, String value, IconData icon, {Color? color, VoidCallback? onTap}) {
    return SizedBox(
      width: isNarrow(context) ? (MediaQuery.of(context).size.width - 38) / 2 : 230,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: (color ?? kBrand).withValues(alpha: 0.12),
                child: Icon(icon, color: color ?? kBrand),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, maxLines: 1, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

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
            final now = DateTime.now();
            final today = os.where((o) {
              final t = DateTime.tryParse('${o['created_at']}')?.toLocal();
              return t != null && t.year == now.year && t.month == now.month && t.day == now.day;
            }).toList();
            final revenue = today
                .where((o) => o['status'] != 'cancelled')
                .fold<num>(0, (a, o) => a + numOf(o['total']));
            final newCount = os.where((o) => o['status'] == 'new').length;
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
            final names = {for (final r in rs) r['id'] as String: '${r['name']}'};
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
                _stat('متاجر شغالة', '$active / ${rs.length}', Icons.storefront, onTap: () => widget.goTo(2)),
                _stat('طلبات جديدة', '$newCount', Icons.notifications_active,
                    color: const Color(0xFF1971C2), onTap: () => widget.goTo(1)),
                _stat('طلبات النهارده', '${today.length}', Icons.receipt_long,
                    color: const Color(0xFF7048E8), onTap: () => widget.goTo(1)),
                _stat('إيراد النهارده', money(revenue), Icons.payments, color: const Color(0xFF2F9E44)),
              ]),
              const SizedBox(height: 24),
              _cols(context, [
                Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('آخر الطلبات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        if (os.isEmpty) const Text('مفيش طلبات'),
                        for (final o in os.take(8))
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('#${o['order_number']}  ${o['customer_name'] ?? ''}'),
                            subtitle: Text('${dt(o['created_at'])}  •  ${money(o['total'])}'),
                            trailing: StatusChip('${o['status']}'),
                          ),
                      ]),
                    ),
                  ),
                Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('اشتراكات قربت تخلص أو منتهية',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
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
                        if (names.isEmpty) const SizedBox.shrink(),
                      ]),
                    ),
                  ),
              ]),
            ]);
          },
        ),
      ),
    ]),
    );
  }
}
