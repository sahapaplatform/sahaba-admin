import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class PaymentsPage extends StatefulWidget {
  /// embedded = بتتعرض جوه صفحة التقارير الواحدة (من غير هيدر مكرر).
  final bool embedded;
  const PaymentsPage({super.key, this.embedded = false});
  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  String _stFilter = 'all'; // all | paid | failed | pending | refunded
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

  /// أسباب فشل الدفع الشائعة بالعربي بدل الرموز الإنجليزية الخام من بوابة الدفع.
  String _failAr(String r) => const {
        'customer_cancelled': 'العميل لغى الدفع',
        'expired': 'انتهت مهلة الدفع (30 دقيقة)',
        'method_switched': 'العميل غيّر وسيلة الدفع',
      }[r] ?? r;

  Widget _statusPill(String s) {
    final col = s == 'paid'
        ? Colors.green.shade700
        : s == 'failed'
            ? Colors.red.shade700
            : s == 'refunded'
                ? Colors.blueGrey
                : Colors.orange.shade800;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: col.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8)),
      child: Text(_st[s] ?? s, style: TextStyle(color: col, fontSize: 12, fontWeight: FontWeight.w700)),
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
      if (widget.embedded)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
          child: Row(children: [
            RestaurantPicker(
                restaurants: _rs,
                value: _rid,
                onChanged: (v) {
                  _rid = v;
                  _load();
                }),
            IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
          ]),
        )
      else
        PageHeader('سجل المدفوعات', actions: [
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
          builder: (ps) {
            final filtered = _stFilter == 'all' ? ps : ps.where((p) => '${p['status']}' == _stFilter).toList();
            return ListView(padding: pagePad(context, top: 16), children: [
              DSection('سجل المدفوعات', Icons.account_balance_wallet_outlined, [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(spacing: 8, children: [
                    ChoiceChip(label: const Text('الكل'), selected: _stFilter == 'all', onSelected: (_) => setState(() => _stFilter = 'all')),
                    for (final e in _st.entries)
                      ChoiceChip(label: Text(e.value), selected: _stFilter == e.key, onSelected: (_) => setState(() => _stFilter = e.key)),
                  ]),
                ),
                if (filtered.isEmpty)
                  emptyState(_stFilter == 'all' ? 'مفيش مدفوعات إلكترونية' : 'مفيش مدفوعات بالحالة دي')
                else
                  for (final p in filtered)
                    Card(
                      child: ListTile(
                        title: Text('طلب #${p['order_number_snapshot']}  •  ${_rname(p['restaurant_id'] as String?)}'),
                        subtitle: Text([
                          dt(p['created_at']),
                          payMethodAr['${p['payment_method']}'] ?? '${p['payment_method']}',
                          if (p['failure_reason'] != null) _failAr('${p['failure_reason']}'),
                        ].join('  •  ')),
                        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(money(p['amount']), style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          _statusPill('${p['status']}'),
                        ]),
                      ),
                    ),
              ], hint: 'ناجحة = الفلوس اتقبضت. فاشلة = محاولة الدفع ما تمتش والعميل مش متخصم منه. معلّقة = لسه في انتظار الدفع وبتتلغي تلقائيا بعد 30 دقيقة. مستردة = المبلغ رجع للعميل على نفس وسيلة الدفع.'),
            ]);
          },
        ),
      ),
    ]),
    );
  }
}
