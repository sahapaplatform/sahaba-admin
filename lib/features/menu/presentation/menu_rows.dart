import '../../../core/constants/app_strings.dart';

part of 'menu_page.dart';

extension on _MenuPageState {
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
