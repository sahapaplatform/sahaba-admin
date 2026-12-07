// نسخة من صفحة المنيو قبل الـrefactor، بتقرا داتا فيك — عشان صورة «قبل».
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/network/api.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/core/widgets/forms.dart';

/// نفس الداتا اللى البعد بيرسمها، عشان المقارنة تبقى عادلة.
final beforeApi = _BeforeApi();

class _BeforeApi {
  Future<List<Map<String, dynamic>>> list(String res, {Map<String, String>? query}) async {
    switch (res) {
      case 'restaurants':
        return [
          {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
          {'id': 'r2', 'number': 2, 'name': 'متجر تاني'},
        ];
      case 'categories':
        return [
          {'id': 'c1', 'name': 'برجر', 'is_active': true},
          {'id': 'c2', 'name': 'مشروبات', 'is_active': false},
        ];
      case 'items':
        return [
          {'id': 'i1', 'category_id': 'c1', 'name': 'تشيز برجر', 'description': 'لحم + جبنة شيدر', 'pricing_mode': 'single', 'base_price': 90, 'is_available': true},
          {'id': 'i2', 'category_id': 'c1', 'name': 'دبل برجر', 'pricing_mode': 'variants', 'is_available': false},
          {'id': 'i3', 'category_id': 'c2', 'name': 'بيبسي', 'pricing_mode': 'single', 'base_price': 20, 'is_available': true},
        ];
      case 'variants':
        return [
          {'id': 'v1', 'menu_item_id': 'i2', 'variant_name': 'وسط', 'price': 120, 'is_available': true},
          {'id': 'v2', 'menu_item_id': 'i2', 'variant_name': 'كبير', 'price': 150, 'is_available': false},
        ];
      case 'modifier-groups':
        return [
          {'id': 'g1', 'name': 'إضافات'},
        ];
    }
    return [];
  }

  void clearCache() {}
}



class OldMenuPage extends StatefulWidget {
  const OldMenuPage({super.key});
  @override
  State<OldMenuPage> createState() => _OldMenuPageState();
}

class _MenuData {
  final List<Map<String, dynamic>> cats, items, variants, groups;
  _MenuData(this.cats, this.items, this.variants, this.groups);
}

class _OldMenuPageState extends State<OldMenuPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  Future<_MenuData>? _f;
  _MenuData? _last;
  String _q = '';

  @override
  void initState() {
    super.initState();
    beforeApi.list('restaurants').then((r) {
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
          beforeApi.list('categories', query: q),
          beforeApi.list('items', query: q),
          beforeApi.list('variants', query: q),
          beforeApi.list('modifier-groups', query: q),
        ]);
        return _last = _MenuData(r[0], r[1], r[2], r[3]);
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

  int? _int(String s) => int.tryParse(s.trim());

  // ---------- categories ----------
  Future<void> _reload() async {
    beforeApi.clearCache();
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
      PageHeader(kMenuPageTitle, actions: [
        SearchBox(hint: kMenuSearchHint, onChanged: (v) => setState(() => _q = v)),
        RestaurantPicker(
            restaurants: _rs,
            value: _rid,
            allowAll: false,
            onChanged: (v) {
              _rid = v;
              _load();
            }),
        const SizedBox(width: 8),
        IconButton(onPressed: () { beforeApi.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: kRefresh),
        FilledButton.icon(onPressed: _rid == null ? null : () => _editCat(), icon: const Icon(Icons.add), label: const Text(kSectionNew)),
      ]),
      Expanded(
        child: _rid == null
            ? emptyPage(kPickStore)
            : Loader<_MenuData>(
                future: _f,
                onRetry: _load,
                builder: (d) {
                  if (d.cats.isEmpty) return emptyPage(kMenuEmptySections);
                  return ListView(padding: pagePad(context), children: [
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                          kMenuIntroTip,
                          style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.black54)),
                    ),
                    for (final cat in d.cats.where((c) =>
                        _q.trim().isEmpty ||
                        '${c['name']}'.toLowerCase().contains(_q.trim().toLowerCase()) ||
                        d.items.any((i) =>
                            i['category_id'] == c['id'] &&
                            '${i['name']}'.toLowerCase().contains(_q.trim().toLowerCase()))))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                if ('${cat['image_url'] ?? ''}'.startsWith('http')) ...[
                                  _thumb(cat['image_url']),
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                    child: Text('${cat['name']}${cat['is_active'] == false ? kHiddenSuffix : ''}',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                                IconButton(
                                    onPressed: () => _editItem(cat),
                                    icon: const Icon(Icons.add_circle_outline),
                                    tooltip: kItemNew),
                                IconButton(
                                    onPressed: () => _editCat(cat), icon: const Icon(Icons.edit_outlined), tooltip: kSectionEdit),
                                IconButton(
                                    onPressed: () => _delCat(cat), icon: const Icon(Icons.delete_outline), tooltip: kClear),
                              ]),
                              const Divider(height: 8),
                              for (final it in d.items.where((i) =>
                                  i['category_id'] == cat['id'] &&
                                  (_q.trim().isEmpty ||
                                      '${cat['name']}'.toLowerCase().contains(_q.trim().toLowerCase()) ||
                                      '${i['name']}'.toLowerCase().contains(_q.trim().toLowerCase()))))
                                _itemRow(cat, it, d.variants.where((v) => v['menu_item_id'] == it['id']).toList()),
                              if (!d.items.any((i) => i['category_id'] == cat['id']))
                                const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text(kMenuEmptyItems, style: TextStyle(color: Colors.grey))),
                            ]),
                          ),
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



extension on _OldMenuPageState {
  Future<void> _editCat([Map<String, dynamic>? c]) async {
    final name = TextEditingController(text: '${c?['name'] ?? ''}');
    final desc = TextEditingController(text: '${c?['description'] ?? ''}');
    final img = TextEditingController(text: '${c?['image_url'] ?? ''}');
    final sort = TextEditingController(text: '${c?['sort_order'] ?? 0}');
    var active = c?['is_active'] != false;
    final ok = await showDialogChecked(
      () => name.text.trim().isEmpty ? kNameRequired : null,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(c == null ? kSectionNew : kSectionEdit),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kSectionName)),
                TextField(controller: desc, decoration: const InputDecoration(labelText: kDescriptionOptional)),
                ImageField(controller: img, restaurantId: _rid!, kind: 'categories'),
                numField(sort, kSortHint),
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(kSectionVisible),
                    value: active,
                    onChanged: (v) => set(() => active = v)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(kSave)),
          ],
        ),
      ),
    );
    if (ok != true) return;
    if (name.text.trim().isEmpty) {
      if (mounted) toast(context, kNameRequired, error: true);
      return;
    }
    final body = {
      'name': name.text.trim(),
      'description': desc.text.trim().isEmpty ? null : desc.text.trim(),
      'image_url': img.text.trim().isEmpty ? null : img.text.trim(),
      'sort_order': _int(sort.text) ?? 0,
      'is_active': active,
    };
    _guard(() async {
      if (c == null) {
        await Api.i.create('categories', {'restaurant_id': _rid, ...body});
      } else {
        await Api.i.update('categories', c['id'] as String, body);
      }
    }, done: kSaved);
  }

  Future<void> _delCat(Map<String, dynamic> c) async {
    if (!await confirmDialog(context, 'مسح القسم "${c['name']}"؟ لازم يكون فاضي.', ok: kClear)) return;
    _guard(() => Api.i.remove('categories', c['id'] as String), done: kDeleted);
  }

  // ---------- items ----------
  Future<void> _editItem(Map<String, dynamic> cat, [Map<String, dynamic>? it]) async {
    final d = _last!;
    final name = TextEditingController(text: '${it?['name'] ?? ''}');
    final desc = TextEditingController(text: '${it?['description'] ?? ''}');
    final img = TextEditingController(text: '${it?['image_url'] ?? ''}');
    final price = TextEditingController(text: it?['base_price'] == null ? '' : '${numOf(it!['base_price'])}');
    final sort = TextEditingController(text: '${it?['sort_order'] ?? 0}');
    var avail = it?['is_available'] != false;
    var mode = '${it?['pricing_mode'] ?? 'single'}';
    // modifier group links
    Set<String> linked = {};
    final before = <String>{};
    if (it != null && d.groups.isNotEmpty) {
      try {
        final j = await Api.i.get('item-modifier-groups', query: {'menu_item_id': it['id'] as String});
        for (final l in ((j as Map)['links'] as List)) {
          before.add((l as Map)['modifier_group_id'] as String);
        }
        linked = {...before};
      } catch (e) {
        if (mounted) toast(context, errText(e), error: true);
        return;
      }
    }
    if (!mounted) return;
    final ok = await showDialogChecked(
      () {
        final p = num.tryParse(price.text.trim());
        return (name.text.trim().isEmpty || (mode == 'single' && (p == null || p < 0))) ? kModNamePriceRequired : null;
      },
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(it == null ? 'صنف جديد في ${cat['name']}' : kItemEdit),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kItemName)),
                TextField(controller: desc, maxLines: 2, decoration: const InputDecoration(labelText: kDescriptionOptional)),
                ImageField(controller: img, restaurantId: _rid!, kind: 'items'),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'single', label: Text(kSinglePrice)),
                    ButtonSegment(value: 'variants', label: Text(kSizesPrices)),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => set(() => mode = s.first),
                ),
                if (mode == 'single') numField(price, kPriceEgp),
                if (mode == 'variants')
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(kSizesAddedFromItem, style: TextStyle(color: Colors.grey)),
                  ),
                numField(sort, kSortHint),
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(kAvailableForOrder),
                    value: avail,
                    onChanged: (v) => set(() => avail = v)),
                if (it != null && d.groups.isNotEmpty) ...[
                  const Divider(),
                  const Text(kModifierGroups, style: TextStyle(fontWeight: FontWeight.bold)),
                  for (final g in d.groups)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${g['name']}'),
                      value: linked.contains(g['id']),
                      onChanged: (v) => set(() {
                        if (v == true) {
                          linked.add(g['id'] as String);
                        } else {
                          linked.remove(g['id']);
                        }
                      }),
                    ),
                ],
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(kSave)),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final p = num.tryParse(price.text.trim());
    if (name.text.trim().isEmpty || (mode == 'single' && (p == null || p < 0))) {
      if (mounted) toast(context, kModNamePriceRequired, error: true);
      return;
    }
    final body = {
      'name': name.text.trim(),
      'description': desc.text.trim().isEmpty ? null : desc.text.trim(),
      'image_url': img.text.trim().isEmpty ? null : img.text.trim(),
      'pricing_mode': mode,
      'base_price': mode == 'single' ? p : null,
      'sort_order': _int(sort.text) ?? 0,
      'is_available': avail,
    };
    _guard(() async {
      if (it == null) {
        await Api.i.create('items', {'restaurant_id': _rid, 'category_id': cat['id'], ...body});
      } else {
        await Api.i.update('items', it['id'] as String, body);
        for (final g in linked.difference(before)) {
          await Api.i.post('item-modifier-groups', {'menu_item_id': it['id'], 'modifier_group_id': g});
        }
        for (final g in before.difference(linked)) {
          await Api.i.del('item-modifier-groups', {'menu_item_id': it['id'], 'modifier_group_id': g});
        }
      }
    }, done: kSaved);
  }

  Future<void> _delItem(Map<String, dynamic> it) async {
    if (!await confirmDialog(context, 'مسح "${it['name']}"؟ لو فيه طلبات قديمة عليه، اقفله من زر "متاح" بدل المسح.', ok: kClear)) return;
    _guard(() => Api.i.remove('items', it['id'] as String), done: kDeleted);
  }

  // ---------- variants ----------
  Future<void> _editVariant(Map<String, dynamic> it, [Map<String, dynamic>? v]) async {
    final name = TextEditingController(text: '${v?['variant_name'] ?? ''}');
    final price = TextEditingController(text: v == null ? '' : '${numOf(v['price'])}');
    final sort = TextEditingController(text: '${v?['sort_order'] ?? 0}');
    final ok = await showForm(context, v == null ? 'حجم جديد لـ ${it['name']}' : kSizeEdit, [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kSizeNameHint)),
      numField(price, kPriceEgp),
      numField(sort, kSortOrder),
    ], check: () {
      final p = num.tryParse(price.text.trim());
      return (name.text.trim().isEmpty || p == null || p < 0) ? kModNamePriceRequired : null;
    });
    if (!ok) return;
    final p = num.tryParse(price.text.trim());
    if (name.text.trim().isEmpty || p == null || p < 0) {
      if (mounted) toast(context, kModNamePriceRequired, error: true);
      return;
    }
    final body = {'variant_name': name.text.trim(), 'price': p, 'sort_order': _int(sort.text) ?? 0};
    _guard(() async {
      if (v == null) {
        await Api.i.create('variants',
            {'restaurant_id': _rid, 'menu_item_id': it['id'], 'is_available': true, ...body});
      } else {
        await Api.i.update('variants', v['id'] as String, body);
      }
    }, done: kSaved);
  }

  Future<void> _delVariant(Map<String, dynamic> v) async {
    if (!await confirmDialog(context, 'مسح الحجم "${v['variant_name']}"؟', ok: kClear)) return;
    _guard(() => Api.i.remove('variants', v['id'] as String), done: kDeleted);
  }
}



extension on _OldMenuPageState {
  Widget _thumb(dynamic url) {
    final u = '${url ?? ''}';
    if (!u.startsWith('http')) {
      return const SizedBox(width: 44, height: 44, child: Icon(Icons.fastfood_outlined, color: Colors.grey));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(u, width: 44, height: 44, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox(width: 44, height: 44, child: Icon(Icons.broken_image_outlined))),
    );
  }

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
  Widget _itemRow(Map<String, dynamic> cat, Map<String, dynamic> it, List<Map<String, dynamic>> vars) {
    final single = it['pricing_mode'] == 'single';
    return Column(children: [
      ResTile(
        contentPadding: EdgeInsets.zero,
        leading: _thumb(it['image_url']),
        title: Text('${it['name']}'),
        subtitle: '${it['description'] ?? ''}'.isEmpty ? null : Text('${it['description']}', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (single)
            Text(money(it['base_price']), style: const TextStyle(fontWeight: FontWeight.w600))
          else ...[
            const Text(kSizes, style: TextStyle(color: Colors.grey)),
            IconButton(
                onPressed: () => _editVariant(it), icon: const Icon(Icons.add, size: 20), tooltip: kSizeNew),
          ],
          const SizedBox(width: 8),
          Switch(
            value: it['is_available'] == true,
            onChanged: (v) => _guard(() => Api.i.update('items', it['id'] as String, {'is_available': v})),
          ),
          IconButton(onPressed: () => _editItem(cat, it), icon: const Icon(Icons.edit_outlined, size: 20), tooltip: kEdit),
          IconButton(onPressed: () => _delItem(it), icon: const Icon(Icons.delete_outline, size: 20), tooltip: kClear),
        ],
      ),
      if (!single)
        for (final v in vars)
          Padding(
            padding: EdgeInsetsDirectional.only(start: isNarrow(context) ? 12 : 54),
            child: ResTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text('${v['variant_name']}'),
              actions: [
                Text(money(v['price']), style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Switch(
                  value: v['is_available'] == true,
                  onChanged: (x) => _guard(() => Api.i.update('variants', v['id'] as String, {'is_available': x})),
                ),
                IconButton(onPressed: () => _editVariant(it, v), icon: const Icon(Icons.edit_outlined, size: 18)),
                IconButton(onPressed: () => _delVariant(v), icon: const Icon(Icons.delete_outline, size: 18)),
              ],
            ),
          ),
    ]);  }
}
