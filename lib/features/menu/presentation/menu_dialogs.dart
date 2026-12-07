import '../../../core/constants/app_strings.dart';

part of 'menu_page.dart';

extension on _MenuPageState {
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
