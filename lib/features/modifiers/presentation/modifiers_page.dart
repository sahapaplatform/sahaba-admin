import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/modifiers_repo.dart';
import '../state/modifiers_cubit.dart';

/// الإضافات: مجموعات وخيارات لكل متجر.
/// الشاشة بترسم ModifiersState بس، والنداءات كلها فى ModifiersCubit.
class ModifiersPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final ModifiersRepo? repo;
  const ModifiersPage({super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ModifiersCubit(repo: repo),
        child: const _ModifiersView(),
      );
}

class _ModifiersView extends StatelessWidget {
  const _ModifiersView();

  Future<void> _editGroup(BuildContext context, {Map<String, dynamic>? g, List<Map<String, dynamic>> options = const []}) async {
    final cubit = context.read<ModifiersCubit>();
    final name = TextEditingController(text: '${g?['name'] ?? ''}');
    final sort = TextEditingController(text: '${g?['sort_order'] ?? 0}');
    // min_select = أقل عدد اختيارات مطلوب من المجموعة (0 = اختيارى). نفس منطق لوحة التاجر:
    // حقل رقمى مش سويتش، والرقم مينفعش يزيد عن الخيارات المفعّلة فى المجموعة.
    // الخيارات بتيجى فى قائمة منفصلة (ModifiersData.options) مش جوّه المجموعة، فبنعدّها من
    // القائمة اللى الشاشة مستلمها. قبل كده كان العدّاد بيقرأ g['options'] اللى مش موجود فى
    // رد الـAPI، فكان بيرجّع صفر دايمًا ويرفض أى رقم أكبر من صفر.
    final minSel = TextEditingController(text: '${numOf(g?['min_select'] ?? 0)}');
    final activeOptions = g == null
        ? 0
        : options
            .where((o) => o['modifier_group_id'] == g['id'] && o['is_active'] != false)
            .length;
    // رسالة «أكبر من عدد الخيارات» موجودة بنصين: نص الشاشة (فى) ونص خريطة أكواد
    // السيرفر (في). المقارنة بالاتنين عشان لو السيرفر هو اللى رفض نعرض العدّ.
    const tooBigTexts = {kModMinSelectTooBig, 'الرقم أكبر من عدد الخيارات المفعّلة في المجموعة'};
    String? saved;
    final ok = await showForm(context, g == null ? kModNewGroup : kModEditGroup, [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kModGroupNameHint)),
      numField(sort, kSortOrder),
      if (g != null) numField(minSel, kModMinSelect, tip: kModMinSelectTip),
    ], check: () {
      if (name.text.trim().isEmpty) return kModGroupNameEmpty;
      if (g == null) return null;
      final v = int.tryParse(minSel.text.trim());
      if (v == null || v < 0) return kModMinSelectInvalid;
      if (activeOptions == 0) return kModMinSelectNoOptions;
      if (v > activeOptions) return '$kModMinSelectTooBig ($activeOptions)';
      return null;
    }, submit: () async {
      final body = <String, dynamic>{
        'name': name.text.trim(),
        'sort_order': int.tryParse(sort.text.trim()) ?? 0,
      };
      if (g != null) body['min_select'] = int.tryParse(minSel.text.trim()) ?? 0;
      final res = await cubit.saveGroup(id: g?['id'] as String?, body: body);
      if (!res.$2) {
        saved = res.$1; // kSaved — بيتقال بعد ما النافذة تقفل
        return null;
      }
      // السيرفر رفض: النافذة تفضل مفتوحة، والقيمة زى ما المستخدم كتبها.
      if (tooBigTexts.contains(res.$1)) {
        // السيرفر عدّ الخيارات المفعّلة بنفسه، فبنعرض عدّه هو — الشاشة ممكن
        // تكون فاكراها من وقت فتح النافذة (خيار اتقفل من تاب تانى مثلًا).
        await cubit.reload();
        final data = await cubit.state.future;
        final fresh = data == null
            ? activeOptions
            : data.options
                .where((o) => o['modifier_group_id'] == g!['id'] && o['is_active'] != false)
                .length;
        return '$kModMinSelectTooBig ($fresh)';
      }
      return res.$1;
    });
    if (!ok) return;
    if (context.mounted && saved != null) toast(context, saved!);
  }

  Future<void> _editOption(BuildContext context, Map<String, dynamic> g, [Map<String, dynamic>? o]) async {
    final cubit = context.read<ModifiersCubit>();
    final name = TextEditingController(text: '${o?['name'] ?? ''}');
    final price = TextEditingController(text: o == null ? '0' : '${numOf(o['price'])}');
    final sort = TextEditingController(text: '${o?['sort_order'] ?? 0}');
    final ok = await showForm(context, o == null ? 'إضافة جديدة في ${g['name']}' : kModEditModifier, [
      TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: kName)),
      numField(price, kModExtraPrice),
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
    final body = {'name': name.text.trim(), 'price': p, 'sort_order': int.tryParse(sort.text.trim()) ?? 0};
    final res = await cubit.saveOption(id: o?['id'] as String?, groupId: g['id'] as String, body: body);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _delGroup(BuildContext context, Map<String, dynamic> g) async {
    if (!await confirmDialog(context, 'مسح مجموعة "${g['name']}"؟', ok: kClear)) return;
    if (!context.mounted) return;
    final res = await context.read<ModifiersCubit>().deleteGroup(g['id'] as String);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _delOption(BuildContext context, Map<String, dynamic> o) async {
    if (!await confirmDialog(context, 'مسح "${o['name']}"؟', ok: kClear)) return;
    if (!context.mounted) return;
    final res = await context.read<ModifiersCubit>().deleteOption(o['id'] as String);
    if (context.mounted) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _toggleGroup(BuildContext context, Map<String, dynamic> g, bool v) async {
    final res = await context.read<ModifiersCubit>().setGroupActive(g['id'] as String, v);
    if (context.mounted && res.$1 != null) toast(context, res.$1!, error: res.$2);
  }

  Future<void> _toggleOption(BuildContext context, Map<String, dynamic> o, bool v) async {
    final res = await context.read<ModifiersCubit>().setOptionActive(o['id'] as String, v);
    if (context.mounted && res.$1 != null) toast(context, res.$1!, error: res.$2);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ModifiersCubit>();
    return PullToRefresh(
      onRefresh: cubit.reload,
      child: BlocBuilder<ModifiersCubit, ModifiersState>(
        builder: (context, s) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(kNavModifiers, actions: [
            SearchBox(hint: kModSearchHint, onChanged: cubit.setQuery),
            RestaurantPicker(
                restaurants: s.restaurants,
                value: s.rid,
                allowAll: false,
                onChanged: cubit.setRestaurant),
            const SizedBox(width: AppSpacing.sm),
            IconButton(onPressed: cubit.refresh, icon: const Icon(Icons.refresh), tooltip: kRefresh),
            FilledButton.icon(
                onPressed: s.rid == null ? null : () => _editGroup(context),
                icon: const Icon(Icons.add),
                label: const Text(kModGroup)),
          ]),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Text(kModLinkTip, style: TextStyle(color: kInkMuted)),
          ),
          Expanded(
            child: s.rid == null
                ? emptyPage(kPickStore)
                : Loader<ModifiersData>(
                    future: s.future,
                    onRetry: cubit.load,
                    builder: (d) {
                      if (d.groups.isEmpty) return emptyPage(kModEmptyGroups);
                      return ListView(padding: pagePad(context), children: [
                        for (final g in ModifiersCubit.visibleGroups(d, s.query))
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Expanded(
                                      child: Row(children: [
                                    Flexible(
                                        child: Text('${g['name']}${g['is_active'] == false ? kHiddenSuffix : ''}',
                                            style: const TextStyle(fontSize: AppText.sizeLg, fontWeight: FontWeight.bold))),
                                    if ((num.tryParse('${g['min_select'] ?? 0}') ?? 0) > 0)
                                      Padding(
                                        padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
                                        child: Chip(
                                          label: Text('$kModRequiredChip ${numOf(g['min_select'])}',
                                              style: const TextStyle(fontSize: AppText.sizeSm)),
                                          visualDensity: VisualDensity.compact,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                      ),
                                  ])),
                                  IconButton(
                                      onPressed: () => _editOption(context, g),
                                      icon: const Icon(Icons.add_circle_outline),
                                      tooltip: kAdd),
                                  Switch(
                                    value: g['is_active'] == true,
                                    onChanged: (v) => _toggleGroup(context, g, v),
                                  ),
                                  IconButton(onPressed: () => _editGroup(context, g: g, options: d.options), icon: const Icon(Icons.edit_outlined)),
                                  IconButton(
                                      onPressed: () => _delGroup(context, g),
                                      icon: const Icon(Icons.delete_outline)),
                                ]),
                                const Divider(height: 8),
                                for (final o in d.options.where((o) => o['modifier_group_id'] == g['id']))
                                  ResTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    title: Text('${o['name']}'),
                                    actions: [
                                      Text('+ ${money(o['price'])}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                      const SizedBox(width: AppSpacing.sm),
                                      Switch(
                                        value: o['is_active'] == true,
                                        onChanged: (v) => _toggleOption(context, o, v),
                                      ),
                                      IconButton(
                                          onPressed: () => _editOption(context, g, o),
                                          icon: const Icon(Icons.edit_outlined, size: 18)),
                                      IconButton(
                                          onPressed: () => _delOption(context, o),
                                          icon: const Icon(Icons.delete_outline, size: 18)),
                                    ],
                                  ),
                                if (!d.options.any((o) => o['modifier_group_id'] == g['id']))
                                  const Padding(
                                      padding: EdgeInsets.all(AppSpacing.sm),
                                      child: Text(kModEmptyModifiers, style: TextStyle(color: kInkMuted))),
                              ]),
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
