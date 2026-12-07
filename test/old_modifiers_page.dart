// نسخة من صفحة الإضافات قبل الـrefactor، بتقرا داتا فيك — عشان صورة «قبل».
import 'package:material_ui/material_ui.dart';
import 'package:sahaba_admin/core/network/api.dart';
import 'package:sahaba_admin/core/core.dart';
import 'package:sahaba_admin/core/widgets/forms.dart';

final beforeApi = _BeforeApi();

class _BeforeApi {
  Future<List<Map<String, dynamic>>> list(String res, {Map<String, String>? query}) async {
    switch (res) {
      case 'restaurants':
        return [
          {'id': 'r1', 'number': 1, 'name': 'متجر أول'},
          {'id': 'r2', 'number': 2, 'name': 'متجر تاني'},
        ];
      case 'modifier-groups':
        return [
          {'id': 'g1', 'name': 'إضافات البرجر', 'is_active': true},
          {'id': 'g2', 'name': 'درجة السواء', 'is_active': false},
        ];
      case 'modifier-options':
        return [
          {'id': 'o1', 'modifier_group_id': 'g1', 'name': 'جبنة شيدر', 'price': 10, 'is_active': true},
          {'id': 'o2', 'modifier_group_id': 'g1', 'name': 'بيكون', 'price': 15, 'is_active': false},
          {'id': 'o3', 'modifier_group_id': 'g2', 'name': 'ميديوم', 'price': 0, 'is_active': true},
        ];
    }
    return [];
  }

  void clearCache() {}
}


class OldModifiersPage extends StatefulWidget {
  const OldModifiersPage({super.key});
  @override
  State<OldModifiersPage> createState() => _OldModifiersPageState();
}

class _ModData {
  final List<Map<String, dynamic>> groups, options;
  _ModData(this.groups, this.options);
}

class _OldModifiersPageState extends State<OldModifiersPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  Future<_ModData>? _f;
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
        final g = await beforeApi.list('modifier-groups', query: q);
        final o = await beforeApi.list('modifier-options', query: q);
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
    final ok = await showForm(context, g == null ? kModNewGroup : kModEditGroup, [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kModGroupNameHint)),
      numField(sort, kSortOrder),
    ], check: () => name.text.trim().isEmpty ? kModGroupNameEmpty : null);
    if (!ok || name.text.trim().isEmpty) return;
    final body = {'name': name.text.trim(), 'sort_order': int.tryParse(sort.text.trim()) ?? 0};
    _guard(() async {
      if (g == null) {
        await Api.i.create('modifier-groups', {'restaurant_id': _rid, 'is_active': true, ...body});
      } else {
        await Api.i.update('modifier-groups', g['id'] as String, body);
      }
    }, done: kSaved);
  }

  Future<void> _editOption(Map<String, dynamic> g, [Map<String, dynamic>? o]) async {
    final name = TextEditingController(text: '${o?['name'] ?? ''}');
    final price = TextEditingController(text: o == null ? '0' : '${numOf(o['price'])}');
    final sort = TextEditingController(text: '${o?['sort_order'] ?? 0}');
    final ok = await showForm(context, o == null ? 'إضافة جديدة في ${g['name']}' : kModEditModifier, [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kName)),
      numField(price, kModExtraPrice),
      numField(sort, kSortOrder),
    ], check: () {
      final p = num.tryParse(price.text.trim());
      return (name.text.trim().isEmpty || p == null || p < 0) ? kModNamePriceRequired : null;
    });
    if (!ok) return;
    final p = num.tryParse(price.text.trim());
    if (name.text.trim().isEmpty || p == null || p < 0) {
      toast(context, kModNamePriceRequired, error: true);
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
    }, done: kSaved);
  }

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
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
      PageHeader(kNavModifiers, actions: [
        SearchBox(hint: kModSearchHint, onChanged: (v) => setState(() => _q = v)),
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
        FilledButton.icon(onPressed: _rid == null ? null : () => _editGroup(), icon: const Icon(Icons.add), label: const Text(kModGroup)),
      ]),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Text(kModLinkTip, style: TextStyle(color: Colors.grey)),
      ),
      Expanded(
        child: _rid == null
            ? emptyPage(kPickStore)
            : Loader<_ModData>(
                future: _f,
                onRetry: _load,
                builder: (d) {
                  if (d.groups.isEmpty) return emptyPage(kModEmptyGroups);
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
                                  child: Text('${g['name']}${g['is_active'] == false ? kHiddenSuffix : ''}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                              IconButton(onPressed: () => _editOption(g), icon: const Icon(Icons.add_circle_outline), tooltip: kAdd),
                              Switch(
                                value: g['is_active'] == true,
                                onChanged: (v) => _guard(() => Api.i.update('modifier-groups', g['id'] as String, {'is_active': v})),
                              ),
                              IconButton(onPressed: () => _editGroup(g), icon: const Icon(Icons.edit_outlined)),
                              IconButton(
                                  onPressed: () async {
                                    if (!await confirmDialog(context, 'مسح مجموعة "${g['name']}"؟', ok: kClear)) return;
                                    _guard(() => Api.i.remove('modifier-groups', g['id'] as String), done: kDeletedF);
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
                                        if (!await confirmDialog(context, 'مسح "${o['name']}"؟', ok: kClear)) return;
                                        _guard(() => Api.i.remove('modifier-options', o['id'] as String), done: kDeletedF);
                                      },
                                      icon: const Icon(Icons.delete_outline, size: 18)),
                                ],
                              ),
                            if (!d.options.any((o) => o['modifier_group_id'] == g['id']))
                              const Padding(padding: EdgeInsets.all(8), child: Text(kModEmptyModifiers, style: TextStyle(color: Colors.grey))),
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
