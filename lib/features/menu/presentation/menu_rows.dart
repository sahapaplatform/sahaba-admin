part of 'menu_page.dart';

extension on _MenuView {
  Widget _thumb(dynamic url) {
    final u = '${url ?? ''}';
    if (!u.startsWith('http')) {
      return const SizedBox(width: AppSizes.thumbSm, height: AppSizes.thumbSm, child: Icon(Icons.fastfood_outlined, color: kInkMuted));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xs),
      child: Image.network(u, width: 44, height: 44, fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox(width: AppSizes.thumbSm, height: AppSizes.thumbSm, child: Icon(Icons.broken_image_outlined))),
    );
  }

  /// صف الصنف وأحجامه، وزر «متاح» بيروح للـcubit.
  Widget _itemRow(
    BuildContext context,
    Map<String, dynamic> cat,
    Map<String, dynamic> it,
    List<Map<String, dynamic>> vars,
  ) {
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
            const Text(kSizes, style: TextStyle(color: kInkMuted)),
            IconButton(
                onPressed: () => _editVariant(context, it), icon: const Icon(Icons.add, size: 20), tooltip: kSizeNew),
          ],
          const SizedBox(width: AppSpacing.sm),
          Switch(
            value: it['is_available'] == true,
            onChanged: (v) => _toggleItem(context, it, v),
          ),
          IconButton(onPressed: () => _editItem(context, cat, it), icon: const Icon(Icons.edit_outlined, size: 20), tooltip: kEdit),
          IconButton(onPressed: () => _delItem(context, it), icon: const Icon(Icons.delete_outline, size: 20), tooltip: kClear),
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
                const SizedBox(width: AppSpacing.sm),
                Switch(
                  value: v['is_available'] == true,
                  onChanged: (x) => _toggleVariant(context, v, x),
                ),
                IconButton(onPressed: () => _editVariant(context, it, v), icon: const Icon(Icons.edit_outlined, size: 18)),
                IconButton(onPressed: () => _delVariant(context, v), icon: const Icon(Icons.delete_outline, size: 18)),
              ],
            ),
          ),
    ]);
  }

  /// تبديل «متاح» مالوش توست نجاح (زى الأول)، وبيورى رسالة لو فشل.
  Future<void> _toggleItem(BuildContext context, Map<String, dynamic> it, bool v) async {
    final res = await context.read<MenuCubit>().setItemAvailable(it['id'] as String, v);
    if (context.mounted && res.$1 != null) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _toggleVariant(BuildContext context, Map<String, dynamic> v, bool x) async {
    final res = await context.read<MenuCubit>().setVariantAvailable(v['id'] as String, x);
    if (context.mounted && res.$1 != null) toast(context, res.$1!, error: res.$2);
  }
}
