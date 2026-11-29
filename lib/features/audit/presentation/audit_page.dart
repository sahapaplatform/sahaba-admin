import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class AuditPage extends StatefulWidget {
  const AuditPage({super.key});
  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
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

  void _load() => setState(() => _f = Api.i.list('audit-logs', query: {if (_rid != null) 'restaurant_id': _rid!}));

  String _rname(String? id) {
    for (final r in _rs) {
      if (r['id'] == id) return '${r['name']}';
    }
    return '';
  }

  static const _actor = {
    'platform_admin': 'أدمن',
    'restaurant_app': 'تطبيق المطعم',
    'system': 'النظام',
    'customer': 'العميل',
  };

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('سجل العمليات', actions: [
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
          builder: (ls) => ls.isEmpty
              ? emptyState('السجل فاضي')
              : ListView.separated(
                  padding: pagePad(context, top: 16),
                  itemCount: ls.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (c, i) {
                    final l = ls[i];
                    return Card(
                      child: ListTile(
                        dense: true,
                        title: Text('${l['action']}', textDirection: TextDirection.ltr, textAlign: TextAlign.right),
                        subtitle: Text([
                          dt(l['created_at']),
                          _actor['${l['actor_type']}'] ?? '${l['actor_type']}',
                          _rname(l['restaurant_id'] as String?),
                          if (l['entity_type'] != null) '${l['entity_type']}',
                        ].where((e) => e.isNotEmpty).join('  •  ')),
                      ),
                    );
                  },
                ),
        ),
      ),
    ]);
  }
}
