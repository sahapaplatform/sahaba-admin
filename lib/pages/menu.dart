import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../common.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});
  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuData {
  final List<Map<String, dynamic>> cats, items, variants;
  _MenuData(this.cats, this.items, this.variants);
}

class _MenuPageState extends State<MenuPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  Future<_MenuData>? _f;

  @override
  void initState() {
    super.initState();
    Api.i.list('restaurants').then((r) {
      if (!mounted) return;
      setState(() {
        _rs = r;
        if (r.isNotEmpty) _rid = r.first['id'] as String;
      });
      _load();
    }).catchError((e) {
      if (mounted) toast(context, errText(e), error: true);
    });
  }

  void _load() {
    if (_rid == null) return;
    final q = {'restaurant_id': _rid!};
    setState(() {
      _f = () async {
        final r = await Future.wait([
          Api.i.list('categories', query: q),
          Api.i.list('items', query: q),
          Api.i.list('variants', query: q),
        ]);
        return _MenuData(r[0], r[1], r[2]);
      }();
    });
  }

  Future<void> _guard(Future<void> Function() fn) async {
    try {
      await fn();
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<String?> _ask(String title, {String label = 'الاسم', String initial = '', bool number = false}) async {
    final ctl = TextEditingController(text: initial);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctl,
          autofocus: true,
          keyboardType: number ? TextInputType.number : null,
          decoration: InputDecoration(labelText: label),
          onSubmitted: (_) => Navigator.pop(c, true),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
        ],
      ),
    );
    if (ok != true || ctl.text.trim().isEmpty) return null;
    return ctl.text.trim();
  }

  Future<void> _addCat() async {
    final n = await _ask('قسم جديد');
    if (n == null) return;
    _guard(() => Api.i.create('categories', {'restaurant_id': _rid, 'name': n}));
  }

  Future<void> _renameCat(Map<String, dynamic> c) async {
    final n = await _ask('تعديل اسم القسم', initial: '${c['name']}');
    if (n == null) return;
    _guard(() => Api.i.update('categories', c['id'] as String, {'name': n}));
  }

  Future<void> _delCat(Map<String, dynamic> c) async {
    if (!await confirmDialog(context, 'مسح قسم "${c['name']}"؟ لازم يكون فاضي.', ok: 'مسح')) return;
    _guard(() => Api.i.remove('categories', c['id'] as String));
  }

  Future<void> _addItem(Map<String, dynamic> cat) async {
    final name = TextEditingController();
    final price = TextEditingController();
    final desc = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('صنف جديد في ${cat['name']}'),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الصنف')),
            TextField(controller: desc, decoration: const InputDecoration(labelText: 'وصف (اختياري)')),
            TextField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'السعر (ج.م)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
        ],
      ),
    );
    if (ok != true) return;
    final p = num.tryParse(price.text.trim());
    if (name.text.trim().isEmpty || p == null || p < 0) {
      if (mounted) toast(context, 'الاسم والسعر مطلوبين', error: true);
      return;
    }
    _guard(() => Api.i.create('items', {
          'restaurant_id': _rid,
          'category_id': cat['id'],
          'name': name.text.trim(),
          'description': desc.text.trim().isEmpty ? null : desc.text.trim(),
          'pricing_mode': 'single',
          'base_price': p,
          'is_available': true,
        }));
  }

  Future<void> _editPrice(Map<String, dynamic> it) async {
    final v = await _ask('سعر ${it['name']}', label: 'السعر (ج.م)', initial: '${numOf(it['base_price'])}', number: true);
    final p = v == null ? null : num.tryParse(v);
    if (p == null || p < 0) return;
    _guard(() => Api.i.update('items', it['id'] as String, {'base_price': p}));
  }

  Future<void> _editVariantPrice(Map<String, dynamic> v) async {
    final s = await _ask('سعر ${v['variant_name']}', label: 'السعر (ج.م)', initial: '${numOf(v['price'])}', number: true);
    final p = s == null ? null : num.tryParse(s);
    if (p == null || p < 0) return;
    _guard(() => Api.i.update('variants', v['id'] as String, {'price': p}));
  }

  Future<void> _delItem(Map<String, dynamic> it) async {
    if (!await confirmDialog(context, 'مسح "${it['name']}"؟', ok: 'مسح')) return;
    _guard(() => Api.i.remove('items', it['id'] as String));
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('المنيو', actions: [
        RestaurantPicker(
            restaurants: _rs,
            value: _rid,
            allowAll: false,
            onChanged: (v) {
              _rid = v;
              _load();
            }),
        const SizedBox(width: 8),
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        FilledButton.icon(onPressed: _rid == null ? null : _addCat, icon: const Icon(Icons.add), label: const Text('قسم')),
      ]),
      Expanded(
        child: _rid == null
            ? emptyState('اختار مطعم')
            : Loader<_MenuData>(
                future: _f,
                onRetry: _load,
                builder: (d) {
                  if (d.cats.isEmpty) return emptyState('مفيش أقسام. ضيف قسم.');
                  return ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
                    for (final cat in d.cats)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(
                                    child: Text('${cat['name']}',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                                IconButton(
                                    onPressed: () => _addItem(cat),
                                    icon: const Icon(Icons.add_circle_outline),
                                    tooltip: 'صنف جديد'),
                                IconButton(
                                    onPressed: () => _renameCat(cat), icon: const Icon(Icons.edit_outlined), tooltip: 'تعديل'),
                                IconButton(
                                    onPressed: () => _delCat(cat), icon: const Icon(Icons.delete_outline), tooltip: 'مسح'),
                              ]),
                              const Divider(height: 8),
                              for (final it in d.items.where((i) => i['category_id'] == cat['id']))
                                _itemRow(it, d.variants.where((v) => v['menu_item_id'] == it['id']).toList()),
                              if (!d.items.any((i) => i['category_id'] == cat['id']))
                                const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text('مفيش أصناف', style: TextStyle(color: Colors.grey))),
                            ]),
                          ),
                        ),
                      ),
                  ]);
                },
              ),
      ),
    ]);
  }

  Widget _itemRow(Map<String, dynamic> it, List<Map<String, dynamic>> vars) {
    final single = it['pricing_mode'] == 'single';
    return Column(children: [
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('${it['name']}'),
        subtitle: '${it['description'] ?? ''}'.isEmpty ? null : Text('${it['description']}', maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (single)
            TextButton(onPressed: () => _editPrice(it), child: Text(money(it['base_price'])))
          else
            const Text('أحجام', style: TextStyle(color: Colors.grey)),
          const SizedBox(width: 8),
          Switch(
            value: it['is_available'] == true,
            onChanged: (v) => _guard(() => Api.i.update('items', it['id'] as String, {'is_available': v})),
          ),
          IconButton(onPressed: () => _delItem(it), icon: const Icon(Icons.delete_outline, size: 20)),
        ]),
      ),
      if (!single)
        for (final v in vars)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text('${v['variant_name']}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                TextButton(onPressed: () => _editVariantPrice(v), child: Text(money(v['price']))),
                Switch(
                  value: v['is_available'] == true,
                  onChanged: (x) => _guard(() => Api.i.update('variants', v['id'] as String, {'is_available': x})),
                ),
              ]),
            ),
          ),
    ]);
  }
}
