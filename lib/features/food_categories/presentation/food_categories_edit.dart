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
      if (label.text.trim().isEmpty) return 'اكتب الاسم الداخلي';
      if (nameAr.text.trim().isEmpty && nameEn.text.trim().isEmpty && imageUrl.trim().isEmpty) {
        return 'لازم صورة أو اسم عرض (عربي أو إنجليزي) واحد على الأقل';
      }
      final cErr = BadgeStyleControls.colorError(color.text, 'اللون');
      if (cErr != null) return cErr;
      if (starts != null && ends != null && !ends!.isAfter(starts!)) return 'تاريخ النهاية لازم يكون بعد البداية';
      if (int.tryParse(sort.text.trim()) == null) return 'الترتيب رقم';
      return null;
    }

    Future<void> pick(void Function(void Function()) set) async {
      final r = await FilePicker.pickFiles(type: FileType.image);
      if (r.isEmpty) return;
      final bytes = await r.first.readAsBytes();
      if (bytes.length > 20 * 1024 * 1024) {
        toast(context, 'الصورة أكبر من 20 ميجا', error: true);
        return;
      }
      set(() => uploading = true);
      try {
        // ضغط في المتصفح قبل الرفع: أقصى مقاس 512px وجودة ~85% زي ما المستخدم طلب
        final prepared = await prepareImage(bytes, maxDim: 512);
        if (prepared == null) {
          toast(context, 'الملف ده مش صورة نقراها. جرّب jpg أو png أو webp', error: true);
          return;
        }
        imageUrl = await Api.i.uploadCategoryImage(prepared.ext, prepared.bytes);
        toast(context, 'اترفعت: ${prepared.summary}');
      } catch (e) {
        toast(context, errText(e), error: true);
      } finally {
        set(() => uploading = false);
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
                      set(() => put(DateTime(d.year, d.month, d.day, lbl == 'ينتهي' ? 23 : 0, lbl == 'ينتهي' ? 59 : 0)));
                    }
                  },
                  child: const Text('اختيار تاريخ'),
                ),
                if (v != null) IconButton(onPressed: () => set(() => put(null)), icon: const Icon(Icons.close, size: 18)),
              ]);
          final hasImg = imageUrl.startsWith('http');
          return AlertDialog(
            title: Text(isNew ? 'تصنيف فرعي جديد' : 'تعديل التصنيف الفرعي'),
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
                                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 40)),
                                )
                              : _avatar(
                                  {'name_ar': nameAr.text, 'name_en': nameEn.text, 'label': label.text, 'color': color.text},
                                  r: 36),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        OutlinedButton.icon(
                          onPressed: uploading ? null : () => pick(set),
                          icon: const Icon(Icons.upload_outlined, size: 18),
                          label: Text(hasImg ? 'تغيير الصورة' : 'رفع صورة'),
                        ),
                        if (hasImg && !uploading)
                          TextButton(onPressed: () => set(() => imageUrl = ''), child: const Text('إزالة')),
                      ]),
                    ]),
                  ),
                  _FoodCategoriesPageState._h('صورة الدايرة اللي بتظهر للعميل. بتترفع من الموبايل أو الكمبيوتر وبتتضغط لوحدها قبل الرفع. لازم صورة أو اسم عرض واحد على الأقل.'),
                  TextField(
                      controller: label,
                      decoration: const InputDecoration(labelText: 'الاسم الداخلي (مطلوب)')),
                  _FoodCategoriesPageState._h('اسم داخلي للأدمن بس، مش بيظهر للعميل في أي حتة. بيفرّق التصنيفات عن بعضها في القايمة دي.'),
                  TextField(
                      controller: nameAr,
                      decoration: const InputDecoration(labelText: 'اسم العرض بالعربي (اختياري)')),
                  _FoodCategoriesPageState._h('الاسم اللي بيتحكت تحت الدايرة عند العميل. سيبه فاضي لو عايز دايرة بصورة بس.'),
                  TextField(
                      controller: nameEn,
                      decoration: const InputDecoration(labelText: 'اسم العرض بالإنجليزي (اختياري)')),
                  _FoodCategoriesPageState._h('بيظهر لما العميل بيستخدم التطبيق بالإنجليزي. لو فاضي بيستخدم العربي.'),
                  DropdownButtonFormField<String?>(
                    initialValue: parentId,
                    decoration: const InputDecoration(labelText: 'تابع لتصنيف رئيسي؟ (اختياري)'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('لا - تصنيف رئيسي مستقل')),
                      for (final p in _list.where((x) => !notParent.contains('${x['id']}')))
                        DropdownMenuItem(value: '${p['id']}', child: Text('تابع لـ ${p['label']}')),
                    ],
                    onChanged: (v) => set(() => parentId = v),
                  ),
                  _FoodCategoriesPageState._h('لو التصنيف ده فرع من تصنيف أكبر، اختار الرئيسي هنا (زي "بيتزا" تابعة لـ "إيطالي"). سيبه "لا" لو ده تصنيف مستقل - وده الأغلب. التابع بيظهر في كاروسيل الرئيسية لوحده زي أي تصنيف، والربط ده للتنظيم بس.'),
                  DropdownButtonFormField<String>(
                    initialValue: _types.any((t) => '${t['id']}' == storeTypeId) ? storeTypeId : null,
                    decoration: const InputDecoration(labelText: 'تابع للتصنيف الرئيسي'),
                    items: [
                      for (final t in _types)
                        DropdownMenuItem(
                            value: '${t['id']}',
                            child: Text(
                                '${t['name_ar'] ?? t['name_en']}${t['is_active'] == true ? '' : ' (مقفول)'}')),
                    ],
                    onChanged: (v) => set(() => storeTypeId = v),
                  ),
                  _FoodCategoriesPageState._h('التصنيف الفرعي ده بيتبع تصنيف رئيسي واحد (مطاعم، ماركت، صيدلية...). ميتربطش بمتاجر من تصنيف رئيسي تاني، وبيظهر للعميل تحت شريط التصنيفات الرئيسية جوه التصنيف ده بس. التصنيفات الرئيسية بتتظبط من شاشة "التصنيفات الرئيسية".'),
                  TextField(
                      controller: alt,
                      decoration: const InputDecoration(labelText: 'نص بديل للصورة (اختياري)')),
                  _FoodCategoriesPageState._h('وصف الصورة اللي بيتقال لقارئ الشاشة أو لو الصورة متحملتش.'),
                  TextField(
                      controller: color,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: 'لون الدايرة (اختياري)', hintText: '#0F6944')),
                  _FoodCategoriesPageState._h('لون خلفية الدايرة وحرف الاسم لما ميكونش فيه صورة. كود hex زي #0F6944.'),
                  numField(sort, 'الترتيب'),
                  _FoodCategoriesPageState._h('الأصغر يظهر الأول في الكاروسيل وفي الشبكة.'),
                  const SizedBox(height: 4),
                  when('يبدأ', starts, (v) => starts = v),
                  when('ينتهي', ends, (v) => ends = v),
                  _FoodCategoriesPageState._h('جدولة اختيارية: التصنيف يظهر من تاريخ البداية ويختفي بعد النهاية. سيبهم "مش محدد" = يظهر دايماً.'),
                  SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('مفعّل'),
                      value: active,
                      onChanged: (v) => set(() => active = v)),
                  _FoodCategoriesPageState._h('لو مقفول، التصنيف بيختفي من الرئيسية فوراً من غير ما يتمسح ولا يفصل من المتاجر.'),
                ]),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
              FilledButton(onPressed: uploading ? null : () => Navigator.pop(ctx, true), child: const Text('حفظ')),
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
        await Api.i.create('food-categories', body);
      } else {
        await Api.i.update('food-categories', c['id'] as String, body);
      }
    }, done: 'اتحفظ');
    if (!okSave && mounted) _edit(c, body);
  }

  Future<void> _del(Map<String, dynamic> c) async {
    final n = _counts['${c['id']}'] ?? 0;
    if (!await confirmDialog(context, 'مسح التصنيف "${c['label']}"؟${n > 0 ? ' هيتحذف من $n متجر.' : ''}',
        ok: 'مسح')) {
      return;
    }
    _guard(() => Api.i.remove('food-categories', c['id'] as String), done: 'اتمسح');
  }
}
