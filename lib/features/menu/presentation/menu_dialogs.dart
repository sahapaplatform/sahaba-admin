part of 'menu_page.dart';

extension on _MenuView {
  Future<void> _editCat(BuildContext context, [Map<String, dynamic>? c]) async {
    final cubit = context.read<MenuCubit>();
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
            width: AppSizes.square,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kSectionName)),
                TextField(controller: desc, decoration: const InputDecoration(labelText: kDescriptionOptional)),
                ImageField(controller: img, restaurantId: cubit.state.rid!, kind: 'categories'),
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
      if (context.mounted) toast(context, kNameRequired, error: true);
      return;
    }
    final body = {
      'name': name.text.trim(),
      'description': desc.text.trim().isEmpty ? null : desc.text.trim(),
      'image_url': img.text.trim().isEmpty ? null : img.text.trim(),
      'sort_order': _int(sort.text) ?? 0,
      'is_active': active,
    };
    final res = await cubit.saveCategory(id: c?['id'] as String?, body: body);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _delCat(BuildContext context, Map<String, dynamic> c) async {
    if (!await confirmDialog(context, 'مسح القسم "${c['name']}"؟ لازم يكون فاضي.', ok: kClear)) return;
    if (!context.mounted) return;
    final res = await context.read<MenuCubit>().deleteCategory(c['id'] as String);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  // ---------- items ----------
  Future<void> _editItem(BuildContext context, Map<String, dynamic> cat, [Map<String, dynamic>? it]) async {
    final cubit = context.read<MenuCubit>();
    final d = cubit.state.data!;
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
        final b = await cubit.itemGroupLinks(it['id'] as String);
        before.addAll(b);
        linked = {...b};
      } catch (e) {
        if (context.mounted) toast(context, errText(e), error: true);
        return;
      }
    }
    if (!context.mounted) return;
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
            width: AppSizes.dialog,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kItemName)),
                TextField(controller: desc, maxLines: 2, decoration: const InputDecoration(labelText: kDescriptionOptional)),
                ImageField(controller: img, restaurantId: cubit.state.rid!, kind: 'items'),
                const SizedBox(height: AppSpacing.sm),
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
                    padding: EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(kSizesAddedFromItem, style: TextStyle(color: kInkMuted)),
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
      if (context.mounted) toast(context, kModNamePriceRequired, error: true);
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
    final res = await cubit.saveItem(
      id: it?['id'] as String?,
      categoryId: cat['id'] as String,
      body: body,
      link: linked.difference(before),
      unlink: before.difference(linked),
    );
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _delItem(BuildContext context, Map<String, dynamic> it) async {
    if (!await confirmDialog(context, 'مسح "${it['name']}"؟ لو فيه طلبات قديمة عليه، اقفله من زر "متاح" بدل المسح.', ok: kClear)) return;
    if (!context.mounted) return;
    final res = await context.read<MenuCubit>().deleteItem(it['id'] as String);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  // ---------- variants ----------
  Future<void> _editVariant(BuildContext context, Map<String, dynamic> it, [Map<String, dynamic>? v]) async {
    final cubit = context.read<MenuCubit>();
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
      if (context.mounted) toast(context, kModNamePriceRequired, error: true);
      return;
    }
    final body = {'variant_name': name.text.trim(), 'price': p, 'sort_order': _int(sort.text) ?? 0};
    final res = await cubit.saveVariant(id: v?['id'] as String?, itemId: it['id'] as String, body: body);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _delVariant(BuildContext context, Map<String, dynamic> v) async {
    if (!await confirmDialog(context, 'مسح الحجم "${v['variant_name']}"؟', ok: kClear)) return;
    if (!context.mounted) return;
    final res = await context.read<MenuCubit>().deleteVariant(v['id'] as String);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }
}
