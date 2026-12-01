import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';

class ModifiersPage extends StatefulWidget {
  const ModifiersPage({super.key});
  @override
  State<ModifiersPage> createState() => _ModifiersPageState();
}

class _ModData {
  final List<Map<String, dynamic>> groups, options;
  _ModData(this.groups, this.options);
}

class _ModifiersPageState extends State<ModifiersPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  Future<_ModData>? _f;
  String _q = '';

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
        final g = await Api.i.list('modifier-groups', query: q);
        final o = await Api.i.list('modifier-options', query: q);
        return _ModData(g, o);
      }();
    });
  }

  Future<void> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _editGroup([Map<String, dynamic>? g]) async {
    final name = TextEditingController(text: '${g?['name'] ?? ''}');
    final sort = TextEditingController(text: '${g?['sort_order'] ?? 0}');
    final ok = await showForm(context, g == null ? 'مجموعة إضافات جديدة' : 'تعديل المجموعة', [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'اسم المجموعة (مثلاً: إضافات)')),
      numField(sort, 'الترتيب'),
    ], check: () => name.text.trim().isEmpty ? 'اكتب اسم المجموعة' : null);
    if (!ok || name.text.trim().isEmpty) return;
    final body = {'name': name.text.trim(), 'sort_order': int.tryParse(sort.text.trim()) ?? 0};
    _guard(() async {
      if (g == null) {
        await Api.i.create('modifier-groups', {'restaurant_id': _rid, 'is_active': true, ...body});
      } else {
        await Api.i.update('modifier-groups', g['id'] as String, body);
      }
    }, done: 'اتحفظ');
  }

  Future<void> _editOption(Map<String, dynamic> g, [Map<String, dynamic>? o]) async {
    final name = TextEditingController(text: '${o?['name'] ?? ''}');
    final price = TextEditingController(text: o == null ? '0' : '${numOf(o['price'])}');
    final sort = TextEditingController(text: '${o?['sort_order'] ?? 0}');
    final ok = await showForm(context, o == null ? 'إضافة جديدة في ${g['name']}' : 'تعديل الإضافة', [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'الاسم')),
      numField(price, 'السعر الإضافي (ج.م)'),
      numField(sort, 'الترتيب'),
    ], check: () {
      final p = num.tryParse(price.text.trim());
      return (name.text.trim().isEmpty || p == null || p < 0) ? 'الاسم والسعر مطلوبين' : null;
    });
    if (!ok) return;
    final p = num.tryParse(price.text.trim());
    if (name.text.trim().isEmpty || p == null || p < 0) {
      toast(context, 'الاسم والسعر مطلوبين', error: true);
      return;
    }
    final body = {'name': name.text.trim(), 'price': p, 'sort_order': int.tryParse(sort.text.trim()) ?? 0};
    _guard(() async {
      if (o == null) {
        await Api.i.create('modifier-options',
            {'restaurant_id': _rid, 'modifier_group_id': g['id'], 'is_active': true, ...body});
      } else {
        await Api.i.update('modifier-options', o['id'] as String, body);
      }
    }, done: 'اتحفظ');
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
      PageHeader('إضافات المنتج', actions: [
        SearchBox(hint: 'ابحث باسم المجموعة أو الإضافة', onChanged: (v) => setState(() => _q = v)),
        RestaurantPicker(
            restaurants: _rs,
            value: _rid,
            allowAll: false,
            onChanged: (v) {
              _rid = v;
              _load();
            }),
        const SizedBox(width: 8),
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        FilledButton.icon(onPressed: _rid == null ? null : () => _editGroup(), icon: const Icon(Icons.add), label: const Text('مجموعة')),
      ]),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Text('اربط المجموعة بالصنف من صفحة المنتجات (تعديل الصنف).', style: TextStyle(color: Colors.grey)),
      ),
      Expanded(
        child: _rid == null
            ? emptyPage('اختار متجر')
            : Loader<_ModData>(
                future: _f,
                onRetry: _load,
                builder: (d) {
                  if (d.groups.isEmpty) return emptyPage('مفيش مجموعات إضافات');
                  return ListView(padding: pagePad(context), children: [
                    for (final g in d.groups.where((g) =>
                        _q.trim().isEmpty ||
                        '${g['name']}'.toLowerCase().contains(_q.trim().toLowerCase()) ||
                        d.options.any((o) =>
                            o['modifier_group_id'] == g['id'] &&
                            '${o['name']}'.toLowerCase().contains(_q.trim().toLowerCase()))))
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(
                                  child: Text('${g['name']}${g['is_active'] == false ? '  (مخفي)' : ''}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                              IconButton(onPressed: () => _editOption(g), icon: const Icon(Icons.add_circle_outline), tooltip: 'إضافة'),
                              Switch(
                                value: g['is_active'] == true,
                                onChanged: (v) => _guard(() => Api.i.update('modifier-groups', g['id'] as String, {'is_active': v})),
                              ),
                              IconButton(onPressed: () => _editGroup(g), icon: const Icon(Icons.edit_outlined)),
                              IconButton(
                                  onPressed: () async {
                                    if (!await confirmDialog(context, 'مسح مجموعة "${g['name']}"؟', ok: 'مسح')) return;
                                    _guard(() => Api.i.remove('modifier-groups', g['id'] as String), done: 'اتمسحت');
                                  },
                                  icon: const Icon(Icons.delete_outline)),
                            ]),
                            const Divider(height: 8),
                            for (final o in d.options.where((o) => o['modifier_group_id'] == g['id']))
                              ResTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text('${o['name']}'),
                                actions: [
                                  Text('+ ${money(o['price'])}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                  const SizedBox(width: 8),
                                  Switch(
                                    value: o['is_active'] == true,
                                    onChanged: (v) => _guard(() => Api.i.update('modifier-options', o['id'] as String, {'is_active': v})),
                                  ),
                                  IconButton(onPressed: () => _editOption(g, o), icon: const Icon(Icons.edit_outlined, size: 18)),
                                  IconButton(
                                      onPressed: () async {
                                        if (!await confirmDialog(context, 'مسح "${o['name']}"؟', ok: 'مسح')) return;
                                        _guard(() => Api.i.remove('modifier-options', o['id'] as String), done: 'اتمسحت');
                                      },
                                      icon: const Icon(Icons.delete_outline, size: 18)),
                                ],
                              ),
                            if (!d.options.any((o) => o['modifier_group_id'] == g['id']))
                              const Padding(padding: EdgeInsets.all(8), child: Text('مفيش إضافات', style: TextStyle(color: Colors.grey))),
                          ]),
                        ),
                      ),
                  ]);
                },
              ),
      ),
    ]),
    );
  }
}
