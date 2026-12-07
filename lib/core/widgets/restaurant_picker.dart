import 'package:material_ui/material_ui.dart';
import '../constants/app_strings.dart';
import 'store_search.dart';
import '../theme/app_spacing.dart';
import '../theme/app_colors.dart';

/// اختيار متجر بالبحث: اكتب رقم المتجر (#12) أو جزء من اسمه أو تليفونه.
class RestaurantPicker extends StatelessWidget {
  final List<Map<String, dynamic>> restaurants;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool allowAll;
  const RestaurantPicker(
      {super.key,
      required this.restaurants,
      required this.value,
      required this.onChanged,
      this.allowAll = true});

  Future<void> _open(BuildContext context) async {
    final picked = await showDialog<({String? id})>(
      context: context,
      builder: (ctx) {
        var q = '';
        return StatefulBuilder(builder: (ctx, set) {
          final shown = restaurants.where((r) => storeMatches(r, q)).take(50).toList();
          return AlertDialog(
            title: const Text(kPickStoreWidgets),
            content: SizedBox(
              width: AppSizes.square,
              height: AppSizes.square,
              child: Column(children: [
                TextField(
                  autofocus: true,
                  onChanged: (v) => set(() => q = v),
                  decoration: const InputDecoration(
                      hintText: kSearchStoreHint,
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: ListView(children: [
                    if (allowAll && q.trim().isEmpty)
                      ListTile(
                          dense: true,
                          title: const Text(kAllStores),
                          onTap: () => Navigator.pop(ctx, (id: null))),
                    for (final r in shown)
                      ListTile(
                          dense: true,
                          title: Text(storeLabel(r)),
                          selected: r['id'] == value,
                          onTap: () => Navigator.pop(ctx, (id: r['id'] as String))),
                    if (shown.isEmpty)
                      const Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Text(kNoStoreFound, style: TextStyle(color: kInkMuted))),
                  ]),
                ),
              ]),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(kAuditActionCancel))],
          );
        });
      },
    );
    if (picked != null) onChanged(picked.id);
  }

  @override
  Widget build(BuildContext context) {
    final cur = restaurants.where((r) => r['id'] == value);
    final label = cur.isEmpty ? (allowAll ? kAllStores : kPickStore) : storeLabel(cur.first);
    return SizedBox(
      width: AppSizes.picker,
      child: OutlinedButton.icon(
        onPressed: () => _open(context),
        icon: const Icon(Icons.search, size: 18),
        label: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
      ),
    );
  }
}
