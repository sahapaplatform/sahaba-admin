part of 'food_categories_page.dart';

extension on _FoodCategoriesPageState {
  Future<void> _edit([Map<String, dynamic>? c, Map<String, dynamic>? draft]) async {
    final src = draft ?? c;
    final isNew = c == null;
    final label = TextEditingController(text: '${src?['label'] ?? ''}');
    final nameAr = TextEditingController(text: '${src?['name_ar'] ?? ''}');
    final nameEn = TextEditingController(text: '${src?['name_en'] ?? ''}');
    final alt = TextEditingController(text: '${src?['image_alt'] ?? ''}');
    final color = TextEditingController(text: '${src?['color'] ?? ''}');
    final sort = TextEditingController(text: '${src?['sort_order'] ?? 0}');
    var active = src?['is_active'] != false;
    DateTime? starts = src?['starts_at'] == null ? null : DateTime.tryParse('${src!['starts_at']}')?.toLocal();
    DateTime? ends = src?['ends_at'] == null ? null : DateTime.tryParse('${src!['ends_at']}')?.toLocal();
    String imageUrl = '${src?['image_url'] ?? ''}';
    String? parentId = src?['parent_id'] as String?;
    // نوع المتجر اللي التصنيف تابع له. الافتراضي: \"مطاعم\" (أو أول نوع) لتصنيف جديد.
    String? storeTypeId = src?['store_type_id'] as String?;
    if (storeTypeId == null || !_types.any((t) => '${t['id']}' == storeTypeId)) {
      storeTypeId = _types.isNotEmpty ? '${_types.first['id']}' : null;
    }
    bool uploading = false;

    // استبعاد التصنيف نفسه وأي تصنيفات تحته من قائمة الأب عشان ميتعملش دورة (أب تحت ابنه).
    final notParent = <String>{'${c?['id']}'};
    var grew = true;
    while (grew) {
      grew = false;
      for (final x in _list) {
        final xid = '${x['id']}';
        if (!notParent.contains(xid) && notParent.contains('${x['parent_id'] ?? ''}')) {
          notParent.add(xid);
          grew = true;
        }
      }
    }

    String? check() {
      if (label.text.trim().isEmpty) return kInternalNameEmpty;
      if (nameAr.text.trim().isEmpty && nameEn.text.trim().isEmpty && imageUrl.trim().isEmpty) {
        return kCategoryNeedsImageOrName;
      }
      final cErr = BadgeStyleControls.colorError(color.text, kColor);
      if (cErr != null) return cErr;
      if (starts != null && ends != null && !ends!.isAfter(starts!)) return kEndAfterStart;
      if (int.tryParse(sort.text.trim()) == null) return kSortMustBeNumber;
      return null;
    }

    Future<void> pick(void Function(void Function()) set) async {
      final r = await FilePicker.pickFiles(type: FileType.image);
      if (r.isEmpty) return;
      final bytes = await r.first.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 20 * 1024 * 1024) {
        toast(context, kImageTooLarge, error: true);
        return;
      }
      set(() => uploading = true);
      try {
        // ضغط في المتصفح قبل الرفع: أقصى مقاس 512px وجودة ~85% زي ما المستخدم طلب
        final prepared = await prepareImage(bytes, maxDim: 512);
        if (!mounted) return;
        if (prepared == null) {
          toast(context, kNotAnImage, error: true);
          return;
        }
        imageUrl = await _cubit.uploadImage(prepared.ext, prepared.bytes);
        if (!mounted) return;
        toast(context, 'اترفعت: ${prepared.summary}');
      } catch (e) {
        if (mounted) toast(context, errText(e), error: true);
      } finally {
        if (mounted) set(() => uploading = false);
      }
    }

    final ok = await showDialogChecked(
      check,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          Widget when(String lbl, DateTime? v, void Function(DateTime?) put) => Row(children: [
                Expanded(child: Text(v == null ? '$lbl: مش محدد' : '$lbl: ${dOnly(v.toIso8601String())}')),
                TextButton(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: v ?? DateTime.now(),
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (d != null) {
                      set(() => put(DateTime(d.year, d.month, d.day, lbl == kEnds ? 23 : 0, lbl == kEnds ? 59 : 0)));
                    }
                  },
                  child: const Text(kPickDate),
                ),
                if (v != null) IconButton(onPressed: () => set(() => put(null)), icon: const Icon(Icons.close, size: 18)),
              ]);
          final hasImg = imageUrl.startsWith('http');
          return AlertDialog(
            title: Text(isNew ? kCategoryNew : kCategoryEdit),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(
                    child: Column(children: [
                      uploading
                          ? const SizedBox(width: 72, height: 72, child: Center(child: CircularProgressIndicator()))
                          : hasImg
                              ? ClipOval(
                                  child: Image.network(imageUrl, width: 72, height: 72, fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, size: 40)),
                                )
                              : _avatar(
                                  {'name_ar': nameAr.text, 'name_en': nameEn.text, 'label': label.text, 'color': color.text},
                                  r: 36),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(spacing: 8, children: [
                        OutlinedButton.icon(
                          onPressed: uploading ? null : () => pick(set),
                          icon: const Icon(Icons.upload_outlined, size: 18),
                          label: Text(hasImg ? kChangeImage : kUploadImage),
                        ),
                        if (hasImg && !uploading)
                          TextButton(onPressed: () => set(() => imageUrl = ''), child: const Text(kRemove)),
                      ]),
                    ]),
                  ),
                  _FoodCategoriesPageState._h(kCategoryImageTip),
                  TextField(
                      controller: label,
                      decoration: const InputDecoration(labelText: kInternalNameLabel)),
                  _FoodCategoriesPageState._h(kInternalNameTip),
                  TextField(
                      controller: nameAr,
                      decoration: const InputDecoration(labelText: kDisplayNameAr)),
                  _FoodCategoriesPageState._h(kDisplayNameTip),
                  TextField(
                      controller: nameEn,
                      decoration: const InputDecoration(labelText: kDisplayNameEn)),
                  _FoodCategoriesPageState._h(kDisplayNameEnTip),
                  DropdownButtonFormField<String?>(
                    initialValue: parentId,
                    decoration: const InputDecoration(labelText: kParentCategoryLabel),
                    items: [
                      const DropdownMenuItem(value: null, child: Text(kIndependentCategory)),
                      for (final p in _list.where((x) => !notParent.contains('${x['id']}')))
                        DropdownMenuItem(value: '${p['id']}', child: Text('تابع لـ ${p['label']}')),
                    ],
                    onChanged: (v) => set(() => parentId = v),
                  ),
                  _FoodCategoriesPageState._h(kParentCategoryTip),
                  DropdownButtonFormField<String>(
                    initialValue: _types.any((t) => '${t['id']}' == storeTypeId) ? storeTypeId : null,
                    decoration: const InputDecoration(labelText: kParentCategorySection),
                    items: [
                      for (final t in _types)
                        DropdownMenuItem(
                            value: '${t['id']}',
                            child: Text(
                                '${t['name_ar'] ?? t['name_en']}${t['is_active'] == true ? '' : kClosedSuffix}')),
                    ],
                    onChanged: (v) => set(() => storeTypeId = v),
                  ),
                  _FoodCategoriesPageState._h(kCategoryStoreTypeTip),
                  TextField(
                      controller: alt,
                      decoration: const InputDecoration(labelText: kImageAltLabel)),
                  _FoodCategoriesPageState._h(kImageAltTip),
                  TextField(
                      controller: color,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: kCategoryColorLabel, hintText: '#0F6944')),
                  _FoodCategoriesPageState._h(kCategoryColorTip),
                  numField(sort, kSortOrder),
                  _FoodCategoriesPageState._h(kCategoriesSortTip),
                  const SizedBox(height: AppSpacing.xs),
                  when(kStarts, starts, (v) => starts = v),
                  when(kEnds, ends, (v) => ends = v),
                  _FoodCategoriesPageState._h(kCategoryScheduleTip),
                  SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(kEnabled),
                      value: active,
                      onChanged: (v) => set(() => active = v)),
                  _FoodCategoriesPageState._h(kCategoryEnabledTip),
                ]),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
              FilledButton(onPressed: uploading ? null : () => Navigator.pop(ctx, true), child: const Text(kSave)),
            ],
          );
        },
      ),
    );
    if (ok != true) return;
    final body = <String, dynamic>{
      'label': label.text.trim(),
      'name_ar': nameAr.text.trim().isEmpty ? null : nameAr.text.trim(),
      'name_en': nameEn.text.trim().isEmpty ? null : nameEn.text.trim(),
      'image_url': imageUrl.startsWith('http') ? imageUrl : null,
      'image_alt': alt.text.trim().isEmpty ? null : alt.text.trim(),
      'color': color.text.trim().isEmpty ? null : color.text.trim().toUpperCase(),
      'parent_id': parentId,
      'store_type_id': storeTypeId,
      'sort_order': int.tryParse(sort.text.trim()) ?? 0,
      'starts_at': starts?.toUtc().toIso8601String(),
      'ends_at': ends?.toUtc().toIso8601String(),
      'is_active': active,
    };
    final okSave = await _guard(() async {
      if (isNew) {
        await _cubit.create(body);
      } else {
        await _cubit.update(c['id'] as String, body);
      }
    }, done: kSaved);
    if (!okSave && mounted) _edit(c, body);
  }

  Future<void> _del(Map<String, dynamic> c) async {
    final n = _counts['${c['id']}'] ?? 0;
    if (!await confirmDialog(context, 'مسح التصنيف "${c['label']}"؟${n > 0 ? ' هيتحذف من $n متجر.' : ''}',
        ok: kClear)) {
      return;
    }
    _guard(() => _cubit.remove(c['id'] as String), done: kDeleted);
  }
}
