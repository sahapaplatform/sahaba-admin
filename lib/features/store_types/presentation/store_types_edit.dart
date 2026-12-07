part of 'store_types_page.dart';

/// فتح حوار التصنيف الرئيسي: [type] موجود = تعديل، null = تصنيف جديد.
Future<void> showStoreTypeEditor(
  BuildContext context, {
  Map<String, dynamic>? type,
}) async {
  final page = context.read<StoreTypesCubit>();
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => StoreTypeFormCubit(
        typeId: type?['id'] as String?,
        type: type,
        repo: page.repo,
      ),
      child: _StoreTypeEditor(type: type),
    ),
  );
  if (saved == true) page.reload();
}

/// الحوار بيرسم StoreTypeFormState بس، والرفع والتحقق والحفظ فى StoreTypeFormCubit.
class _StoreTypeEditor extends StatelessWidget {
  final Map<String, dynamic>? type;
  const _StoreTypeEditor({this.type});

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<StoreTypeFormCubit>();
    final r = await FilePicker.pickFiles(type: FileType.image);
    if (r.isEmpty) return;
    final bytes = await r.first.readAsBytes();
    final res = await cubit.upload(bytes);
    if (res != null && context.mounted) toast(context, res.$1, error: res.$2);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreTypeFormCubit>();
    final isNew = type == null;
    final nameAr = TextEditingController(text: '${type?['name_ar'] ?? ''}');
    final nameEn = TextEditingController(text: '${type?['name_en'] ?? ''}');
    final color = TextEditingController(text: '${type?['color'] ?? ''}');
    final sort = TextEditingController(text: '${type?['sort_order'] ?? 0}');

    StoreTypeFormInputs inputs() => StoreTypeFormInputs(
      nameAr: nameAr.text,
      nameEn: nameEn.text,
      color: color.text,
      sort: sort.text,
    );

    return BlocBuilder<StoreTypeFormCubit, StoreTypeFormState>(
      builder: (context, s) => AlertDialog(
        title: Text(isNew ? kStoreTypeNew : kStoreTypeEdit),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      s.uploading
                          ? const SizedBox(
                              width: 72,
                              height: 72,
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : s.hasImage
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              child: Image.network(
                                s.imageUrl,
                                width: 96,
                                height: 72,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.broken_image_outlined,
                                  size: 40,
                                ),
                              ),
                            )
                          : _avatar({
                              'name_ar': nameAr.text,
                              'name_en': nameEn.text,
                              'color': color.text,
                            }, r: 36),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: s.uploading
                                ? null
                                : () => _pick(context),
                            icon: const Icon(Icons.upload_outlined, size: 18),
                            label: Text(
                              s.hasImage ? kChangeImage : kUploadImage,
                            ),
                          ),
                          if (s.hasImage && !s.uploading)
                            TextButton(
                              onPressed: cubit.clearImage,
                              child: const Text(kRemove),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                _h(kStoreTypeImageTip),
                TextField(
                  controller: nameAr,
                  decoration: const InputDecoration(
                    labelText: kStoreTypeNameAr,
                  ),
                ),
                _h(kStoreTypeNameHint),
                TextField(
                  controller: nameEn,
                  decoration: const InputDecoration(
                    labelText: kStoreTypeNameEn,
                  ),
                ),
                _h(kNameEnTip),
                TextField(
                  controller: color,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: kStoreTypeColorLabel,
                    hintText: '#0F6944',
                  ),
                ),
                _h(kStoreTypeColorTip),
                numField(sort, kSortOrder),
                _h(kStoreTypesSortTip),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(kEnabled),
                  subtitle: const Text(kStoreTypesTip),
                  value: s.active,
                  onChanged: cubit.setActive,
                ),
                _h(kStoreTypeEnabledTip),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(kAuditActionCancel),
          ),
          FilledButton(
            onPressed: s.uploading || s.busy
                ? null
                : () async {
                    final res = await cubit.save(inputs());
                    if (res == null || !context.mounted) return;
                    if (res.$2) {
                      toast(context, res.$1, error: true);
                      return;
                    }
                    toast(context, res.$1);
                    Navigator.pop(context, true);
                  },
            child: const Text(kSaved),
          ),
        ],
      ),
    );
  }
}
