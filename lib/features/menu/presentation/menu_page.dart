import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/menu_repo.dart';
import '../state/menu_cubit.dart';

part 'menu_dialogs.dart';
part 'menu_rows.dart';

/// منيو المتجر: الأقسام والأصناف والأحجام.
/// الشاشة بترسم MenuState بس، والنداءات كلها فى MenuCubit.
class MenuPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final MenuRepo? repo;
  const MenuPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => MenuCubit(repo: repo),
        child: const _MenuView(),
      );
}

class _MenuView extends StatelessWidget {
  const _MenuView();

  int? _int(String s) => int.tryParse(s.trim());

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MenuCubit>();
    return PullToRefresh(
      onRefresh: cubit.reload,
      child: BlocBuilder<MenuCubit, MenuState>(
        builder: (context, s) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(kMenuPageTitle, actions: [
            SearchBox(hint: kMenuSearchHint, onChanged: cubit.setQuery),
            RestaurantPicker(
                restaurants: s.restaurants,
                value: s.rid,
                allowAll: false,
                onChanged: cubit.setRestaurant),
            const SizedBox(width: AppSpacing.sm),
            IconButton(onPressed: cubit.refresh, icon: const Icon(Icons.refresh), tooltip: kRefresh),
            FilledButton.icon(
                onPressed: s.rid == null ? null : () => _editCat(context),
                icon: const Icon(Icons.add),
                label: const Text(kSectionNew)),
          ]),
          Expanded(
            child: s.rid == null
                ? emptyPage(kPickStore)
                : Loader<MenuData>(
                    future: s.future,
                    onRetry: cubit.load,
                    builder: (d) {
                      if (d.cats.isEmpty) return emptyPage(kMenuEmptySections);
                      return ListView(padding: pagePad(context), children: [
                        const Padding(
                          padding: EdgeInsets.only(bottom: AppSpacing.md),
                          child: Text(
                              kMenuIntroTip,
                              style: TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
                        ),
                        for (final cat in MenuCubit.visibleCats(d, s.query))
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    if ('${cat['image_url'] ?? ''}'.startsWith('http')) ...[
                                      _thumb(cat['image_url']),
                                      const SizedBox(width: AppSpacing.md),
                                    ],
                                    Expanded(
                                        child: Text(
                                            '${cat['name']}${cat['is_active'] == false ? kHiddenSuffix : ''}',
                                            style: const TextStyle(
                                                fontSize: AppText.sizeLg, fontWeight: FontWeight.bold))),
                                    IconButton(
                                        onPressed: () => _editItem(context, cat),
                                        icon: const Icon(Icons.add_circle_outline),
                                        tooltip: kItemNew),
                                    IconButton(
                                        onPressed: () => _editCat(context, cat),
                                        icon: const Icon(Icons.edit_outlined),
                                        tooltip: kSectionEdit),
                                    IconButton(
                                        onPressed: () => _delCat(context, cat),
                                        icon: const Icon(Icons.delete_outline),
                                        tooltip: kClear),
                                  ]),
                                  const Divider(height: 8),
                                  for (final it in MenuCubit.visibleItems(d, cat, s.query))
                                    _itemRow(
                                        context,
                                        cat,
                                        it,
                                        d.variants
                                            .where((v) => v['menu_item_id'] == it['id'])
                                            .toList()),
                                  if (!d.items.any((i) => i['category_id'] == cat['id']))
                                    const Padding(
                                        padding: EdgeInsets.all(AppSpacing.sm),
                                        child: Text(kMenuEmptyItems, style: TextStyle(color: kInkMuted))),
                                ]),
                              ),
                            ),
                          ),
                      ]);
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}
