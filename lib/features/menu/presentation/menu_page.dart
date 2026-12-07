import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';

part 'menu_dialogs.dart';
part 'menu_rows.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});
  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuData {
  final List<Map<String, dynamic>> cats, items, variants, groups;
  _MenuData(this.cats, this.items, this.variants, this.groups);
}

class _MenuPageState extends State<MenuPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
  Future<_MenuData>? _f;
  _MenuData? _last;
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
        final r = await Future.wait([
          Api.i.list('categories', query: q),
          Api.i.list('items', query: q),
          Api.i.list('variants', query: q),
          Api.i.list('modifier-groups', query: q),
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
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: kRefresh),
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
