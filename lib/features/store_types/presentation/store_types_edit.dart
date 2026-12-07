import '../../../core/constants/app_strings.dart';

part of 'store_types_page.dart';

extension on _StoreTypesPageState {
  Future<void> _edit([Map<String, dynamic>? t]) async {
    final isNew = t == null;
    final nameAr = TextEditingController(text: '${t?['name_ar'] ?? ''}');
    final nameEn = TextEditingController(text: '${t?['name_en'] ?? ''}');
    final color = TextEditingController(text: '${t?['color'] ?? ''}');
    final sort = TextEditingController(text: '${t?['sort_order'] ?? 0}');
    var active = t?['is_active'] != false;
    String imageUrl = '${t?['image_url'] ?? ''}';
    bool uploading = false;

    String? check() {
      if (nameAr.text.trim().isEmpty) return kStoreTypeNameEmpty;
      final cErr = BadgeStyleControls.colorError(color.text, kColor);
      if (cErr != null) return cErr;
      if (int.tryParse(sort.text.trim()) == null) return kSortMustBeNumber;
      return null;
    }

    Future<void> pick(void Function(void Function()) set) async {
      final r = await FilePicker.pickFiles(type: FileType.image);
      if (r.isEmpty) return;
      final bytes = await r.first.readAsBytes();
      if (bytes.length > 20 * 1024 * 1024) {
        toast(context, kImageTooLarge, error: true);
        return;
      }
      set(() => uploading = true);
      try {
        final prepared = await prepareImage(bytes, maxDim: 512);
        if (prepared == null) {
          toast(context, kNotAnImage, error: true);
          return;
        }
        imageUrl = await Api.i.uploadPublicImage('store-types', prepared.ext, prepared.bytes);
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
          final hasImg = imageUrl.startsWith('http');
          return AlertDialog(
            title: Text(isNew ? kStoreTypeNew : kStoreTypeEdit),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(
                    child: Column(children: [
                      uploading
                          ? const SizedBox(width: 72, height: 72, child: Center(child: CircularProgressIndicator()))
                          : hasImg
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(imageUrl, width: 96, height: 72, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 40)),
                                )
                              : _avatar({'name_ar': nameAr.text, 'name_en': nameEn.text, 'color': color.text}, r: 36),
                      const SizedBox(height: 8),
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
                  _StoreTypesPageState._h(kStoreTypeImageTip),
                  TextField(
                      controller: nameAr,
                      decoration: const InputDecoration(labelText: kStoreTypeNameAr)),
                  _StoreTypesPageState._h(kStoreTypeNameHint),
                  TextField(
                      controller: nameEn,
                      decoration: const InputDecoration(labelText: kStoreTypeNameEn)),
                  _StoreTypesPageState._h(kNameEnTip),
                  TextField(
                      controller: color,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(labelText: kStoreTypeColorLabel, hintText: '#0F6944')),
                  _StoreTypesPageState._h(kStoreTypeColorTip),
                  numField(sort, kSortOrder),
                  _StoreTypesPageState._h(kStoreTypesSortTip),
                  SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(kEnabled),
                      subtitle: const Text(kStoreTypesTip),
                      value: active,
                      onChanged: (v) => set(() => active = v)),
                  _StoreTypesPageState._h(kStoreTypeEnabledTip),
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
      'name_ar': nameAr.text.trim(),
      'name_en': nameEn.text.trim().isEmpty ? null : nameEn.text.trim(),
      'image_url': imageUrl.startsWith('http') ? imageUrl : null,
      'color': color.text.trim().isEmpty ? null : color.text.trim().toUpperCase(),
      'sort_order': int.tryParse(sort.text.trim()) ?? 0,
      'is_active': active,
    };
    await _guard(() async {
      if (isNew) {
        await Api.i.create('store-types', body);
      } else {
        await Api.i.update('store-types', t['id'] as String, body);
      }
    }, done: kSaved);
  }
}
