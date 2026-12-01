import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key});
  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  Future<List<Map<String, dynamic>>>? _f;

  @override
  void initState() {
    super.initState();
    Api.i.list('restaurants').then((r) {
      if (mounted) setState(() => _rs = r);
    }).catchError((_) {});
    _load();
  }

  void _load() => setState(() => _f = Api.i.list('payments', query: {if (_rid != null) 'restaurant_id': _rid!}));

  String _rname(String? id) {
    for (final r in _rs) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  static const _st = {'paid': 'ناجحة', 'failed': 'فاشلة', 'pending': 'معلّقة', 'refunded': 'مستردة'};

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
      PageHeader('المدفوعات', actions: [
        RestaurantPicker(
            restaurants: _rs,
            value: _rid,
            onChanged: (v) {
              _rid = v;
              _load();
            }),
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh)),
      ]),
      Expanded(
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: _load,
          builder: (ps) => ps.isEmpty
              ? emptyPage('مفيش مدفوعات إلكترونية')
              : ListView.separated(
                  padding: pagePad(context, top: 16),
                  itemCount: ps.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (c, i) {
                    final p = ps[i];
                    final s = '${p['status']}';
                    final col = s == 'paid'
                        ? Colors.green.shade700
                        : s == 'failed'
                            ? Colors.red.shade700
                            : Colors.orange.shade800;
                    return Card(
                      child: ListTile(
                        title: Text('طلب #${p['order_number_snapshot']}  •  ${_rname(p['restaurant_id'] as String?)}'),
                        subtitle: Text([
                          dt(p['created_at']),
                          payMethodAr['${p['payment_method']}'] ?? '${p['payment_method']}',
                          if (p['failure_reason'] != null) ('${p['failure_reason']}' == 'customer_cancelled' ? 'العميل لغى الدفع' : '${p['failure_reason']}'),
                        ].join('  •  ')),
                        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(money(p['amount']), style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(_st[s] ?? s, style: TextStyle(color: col, fontSize: 12)),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ),
    ]),
    );
  }
}
