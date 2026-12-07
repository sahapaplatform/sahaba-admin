import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/discounts_repo.dart';
import '../state/discount_form_cubit.dart';
import '../state/discounts_cubit.dart';

/// Discounts: a percentage or fixed amount off the item price, for all restaurants or one restaurant
/// (the whole menu or chosen items). The customer site shows a badge on the restaurant card and the
/// old price struck through next to the new one. Everything is read from the backend.
/// الويدجت بيرسم DiscountsState بس، والنداءات كلها فى DiscountsCubit.
class DiscountsPage extends StatelessWidget {
  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final DiscountsRepo? repo;

  /// الساعة اللي بنحسب بيها بداية ونهاية الخصومات؛ الاختبارات بتثبّتها.
  final DateTime Function()? clock;
  const DiscountsPage({super.key, this.repo, this.clock});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => DiscountsCubit(repo: repo),
        child: _DiscountsView(clock: clock),
      );
}

String _rname(List<Map<String, dynamic>> rs, dynamic id) =>
    id == null ? kAllStores : rs.firstWhere((r) => r['id'] == id, orElse: () => {'name': '-'})['name'] as String;

/// مصدر الخصم ومين عمله. الـAPI بيرجّع source وsource_store_name
/// وsource_store_phone مع كل خصم (من سجل التدقيق): التاجر بيكتب
/// discount_created باسم merchant_dashboard، والأدمن باسم platform_admin.
String _source(Map<String, dynamic> d) {
  final via = '${d['source'] ?? ''}';
  if (via == 'merchant_dashboard') {
    final n = '${d['source_store_name'] ?? ''}'.trim();
    final p = '${d['source_store_phone'] ?? ''}'.trim();
    return '$kSourceMerchant${n.isEmpty ? '' : ' — $n'}${p.isEmpty ? '' : ' ($p)'}';
  }
  if (via == 'platform_admin') return kSourcePlatform;
  return kSourceUnknown;
}

String _when(Map<String, dynamic> d) {
  final s = d['starts_at'], e = d['ends_at'];
  if (s == null && e == null) return kNoSchedule;
  return '${s == null ? kFromNow : 'من ${dOnly(s)}'}  ${e == null ? kNoEndDate : 'إلى ${dOnly(e)}'}';
}

class _DiscountsView extends StatelessWidget {
  final DateTime Function()? clock;
  const _DiscountsView({this.clock});

  /// الحالة الفعلية للخصم: العلم المخزّن + تاريخ البداية والنهاية.
  OfferPhase _phase(Map<String, dynamic> d, DateTime? now) => offerPhaseOf(
        storedActive: d['is_active'] == true,
        startsAt: d['starts_at'] == null ? null : '${d['starts_at']}',
        endsAt: d['ends_at'] == null ? null : '${d['ends_at']}',
        now: now,
      );

  Future<void> _edit(BuildContext context, DiscountsState s,
      [Map<String, dynamic>? c, Map<String, dynamic>? draft]) async {
    final cubit = context.read<DiscountsCubit>();
    final rs = s.restaurants;
    final src = draft ?? c;
    final isNew = c == null;
    final title = TextEditingController(text: '${src?['title'] ?? ''}');
    final value = TextEditingController(text: src == null ? '' : '${numOf(src['discount_value'])}');
    final labelAr = TextEditingController(text: '${src?['label_ar'] ?? ''}');
    final labelEn = TextEditingController(text: '${src?['label_en'] ?? ''}');
    // badge background is kept as #RRGGBB plus an opacity slider (saved as #RRGGBBAA); the text color is never transparent
    final rawBg = '${src?['badge_color'] ?? ''}';
    final bgHex = TextEditingController(text: rawBg.length >= 7 ? rawBg.substring(0, 7) : '');
    final fgHex = TextEditingController(text: '${src?['badge_text_color'] ?? ''}');
    final minOrder =
        TextEditingController(text: src?['min_order_amount'] == null ? '' : '${numOf(src?['min_order_amount'])}');
    final maxDisc =
        TextEditingController(text: src?['max_discount_amount'] == null ? '' : '${numOf(src?['max_discount_amount'])}');
    final form = DiscountFormCubit(discount: src, restaurantId: s.rid, repo: cubit.repo);

    DiscountFormInputs inputs() => DiscountFormInputs(
          title: title.text,
          value: value.text,
          labelAr: labelAr.text,
          labelEn: labelEn.text,
          bgHex: bgHex.text,
          fgHex: fgHex.text,
          minOrder: minOrder.text,
          maxDisc: maxDisc.text,
        );

    final ok = await showDialogChecked(
      () => form.validate(inputs()),
      context: context,
      builder: (ctx) => BlocProvider<DiscountFormCubit>.value(
        value: form,
        child: BlocBuilder<DiscountFormCubit, DiscountFormState>(
          builder: (ctx, st) {
            Widget when(String label, DateTime? v, void Function(DateTime?) put) => Row(children: [
                  Expanded(child: Text(v == null ? label : '$label: ${dOnly(v.toIso8601String())}')),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: v ?? DateTime.now(),
                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now().add(const Duration(days: 3650)),
                      );
                      if (d != null) {
                        put(DateTime(d.year, d.month, d.day, label == kEnds ? 23 : 0, label == kEnds ? 59 : 0));
                      }
                    },
                    child: const Text(kPickDate),
                  ),
                  if (v != null) IconButton(onPressed: () => put(null), icon: const Icon(Icons.close, size: 18)),
                ]);
            return AlertDialog(
              title: Text(isNew ? kDiscountNew : kDiscountEdit),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    DSection(kDiscount, Icons.local_offer_outlined, [
                      if (isNew) ...[
                        const Text(kIncludes, style: TextStyle(fontSize: AppText.sizeXs, fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.xs),
                        RestaurantPicker(restaurants: rs, value: st.rid, onChanged: form.setRid),
                      ] else
                        Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: Text('يشمل: ${_rname(rs, st.rid)}',
                                style: const TextStyle(fontWeight: FontWeight.bold))),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(controller: title, decoration: const InputDecoration(labelText: kInternalNameOptional)),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'percentage', label: Text(kPercentLabel)),
                          ButtonSegment(value: 'fixed_amount', label: Text(kFixedAmount)),
                        ],
                        selected: {st.type},
                        onSelectionChanged: (v) => form.setType(v.first),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      numField(value, st.type == 'percentage' ? kDiscountPercent : kDiscountFixedPerItem),
                      DropdownButtonFormField<String>(
                        initialValue: st.fundedBy,
                        isExpanded: true,
                        decoration: InputDecoration(label: fieldLabel(kDiscountFundedBy, kDiscountFundedByTip)),
                        items: const [
                          DropdownMenuItem<String>(value: 'restaurant', child: Text(kFundedByStore)),
                          DropdownMenuItem<String>(value: 'platform', child: Text(kFundedBySahaba)),
                        ],
                        onChanged: (v) => form.setFundedBy(v ?? 'restaurant'),
                      ),
                    ], step: 1),
                    DSection(kNavGroupProducts, Icons.restaurant_menu_outlined, [
                          if (st.rid == null)
                            const Text(kDiscountAllStoresTip, style: TextStyle(fontSize: AppText.sizeXs))
                          else ...[
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(value: true, label: Text(kAllProducts)),
                                ButtonSegment(value: false, label: Text(kSelectedProducts)),
                              ],
                              selected: {st.wholeMenu},
                              onSelectionChanged: (v) => form.setWholeMenu(v.first),
                            ),
                            if (!st.wholeMenu) ...[
                              const SizedBox(height: AppSpacing.sm),
                              if (st.loadingItems || st.itemsFor != st.rid)
                                const Padding(
                                    padding: EdgeInsets.all(AppSpacing.sm), child: Center(child: CircularProgressIndicator()))
                              else if (st.items.isEmpty)
                                const Padding(padding: EdgeInsets.all(AppSpacing.sm), child: Text(kStoreNoProducts))
                              else ...[
                                TextField(
                                  onChanged: form.setItemQuery,
                                  decoration: const InputDecoration(
                                      hintText: kSearchProducts,
                                      prefixIcon: Icon(Icons.search, size: 20),
                                      isDense: true,
                                      border: OutlineInputBorder()),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Row(children: [
                                  Expanded(
                                      child: Text('مختار ${st.chosen.length} من ${st.items.length}',
                                          style: const TextStyle(fontSize: AppText.sizeXs, fontWeight: FontWeight.w700))),
                                  TextButton(onPressed: form.selectAll, child: const Text(kSelectAll)),
                                  TextButton(onPressed: form.clearChosen, child: const Text(kClear)),
                                ]),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxHeight: 220),
                                  child: ListView(shrinkWrap: true, children: [
                                    for (final it in st.shownItems)
                                      CheckboxListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        title: Text('${it['name']}'),
                                        value: st.chosen.contains(it['id']),
                                        onChanged: (_) => form.toggleItem(it['id'] as String),
                                      ),
                                    if (st.shownItems.isEmpty)
                                      const Padding(
                                          padding: EdgeInsets.all(AppSpacing.sm),
                                          child: Text(kNoProductByName, style: TextStyle(color: kInkMuted))),
                                  ]),
                                ),
                              ],
                            ],
                          ],
                        ], step: 2,
                        hint: kDiscountProductsTip),
                    DSection(kConditions, Icons.rule_outlined, [
                          TextField(
                            controller: minOrder,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(label: fieldLabel(kMin, kDiscountMinTip)),
                          ),
                          TextField(
                            controller: maxDisc,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(label: fieldLabel(kMax, kDiscountMaxTip)),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          when(kStarts, st.starts, form.setStarts),
                          when(kEnds, st.ends, form.setEnds),
                        ], collapsed: true,
                        hint: kDiscountConditionsTip),
                    DSection(kBadge, Icons.style_outlined, [
                          TextField(controller: labelAr, decoration: const InputDecoration(labelText: kBadgeTextArAuto)),
                          TextField(controller: labelEn, decoration: const InputDecoration(labelText: kBadgeTextEn)),
                          const SizedBox(height: AppSpacing.md),
                          BadgeStyleControls(
                            previewText: labelAr.text.trim().isEmpty ? kAuditEntityDiscount : labelAr.text.trim(),
                            bgColor: bgHex,
                            bgOpacity: st.bgOpacity,
                            onBgOpacity: form.setOpacity,
                            textColor: fgHex,
                            defaultBgHex: '#CFFF04',
                            defaultFgHex: '#16200A',
                            bgPresets: const [
                              '#CFFF04',
                              '#E53935',
                              '#FB8C00',
                              '#FDD835',
                              '#43A047',
                              '#1E88E5',
                              '#8E24AA',
                              '#212121'
                            ],
                            fgPresets: const ['#16200A', '#FFFFFF', '#000000', '#E53935', '#1E88E5', '#FDD835'],
                            onChanged: () {},
                          ),
                        ], collapsed: true,
                        hint: kBadgeTextAutoTip),
                    SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(kEnabled),
                        value: st.active,
                        onChanged: form.setActive),
                  ]),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(kSave)),
              ],
            );
          },
        ),
      ),
    );
    if (ok != true) {
      await form.close();
      return;
    }
    if (!context.mounted) return;
    final bad = form.validate(inputs());
    if (bad != null) {
      toast(context, bad, error: true);
      await form.close();
      return;
    }
    final body = form.body(inputs());
    await form.close();
    final res = await cubit.save(
      id: isNew ? null : c['id'] as String,
      body: isNew ? {'restaurant_id': form.state.rid, ...body} : body,
    );
    if (res != null && context.mounted) toast(context, res.$1, error: res.$2);
    if (res != null && res.$2 && context.mounted) _edit(context, s, c, body);
  }

  Future<void> _del(BuildContext context, Map<String, dynamic> c) async {
    if (!await confirmDialog(context, kDiscountDeleteConfirm, ok: kClear)) return;
    if (!context.mounted) return;
    final res = await context.read<DiscountsCubit>().remove(c['id'] as String);
    if (res != null && context.mounted) toast(context, res.$1, error: res.$2);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<DiscountsCubit, DiscountsState>(
        builder: (context, s) {
          final cubit = context.read<DiscountsCubit>();
          return PullToRefresh(
            onRefresh: cubit.reload,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              PageHeader(kNavDiscounts, actions: [
                infoTip(kDiscountsIntroTip),
                SearchBox(hint: kDiscountsSearchHint, onChanged: cubit.setQuery),
                RestaurantPicker(restaurants: s.restaurants, value: s.rid, onChanged: cubit.setRestaurant),
                const SizedBox(width: AppSpacing.sm),
                IconButton(onPressed: cubit.reload, icon: const Icon(Icons.refresh), tooltip: kRefresh),
                FilledButton.icon(
                    onPressed: s.restaurants.isEmpty ? null : () => _edit(context, s),
                    icon: const Icon(Icons.add),
                    label: const Text(kAuditEntityDiscount)),
              ]),
              Expanded(
                child: Loader<List<Map<String, dynamic>>>(
                  future: s.future,
                  onRetry: cubit.load,
                  builder: (all) {
                    final now = clock?.call();
                    // a restaurant filter also shows the discounts that cover every restaurant
                    var list = s.rid == null
                        ? all
                        : all.where((d) => d['restaurant_id'] == null || d['restaurant_id'] == s.rid).toList();
                    if (s.query.trim().isNotEmpty) {
                      list = list.where((d) {
                        final r = s.restaurants.where((x) => x['id'] == d['restaurant_id']);
                        return '${d['title'] ?? ''}'.toLowerCase().contains(s.query.trim().toLowerCase()) ||
                            (r.isNotEmpty && storeMatches(r.first, s.query));
                      }).toList();
                    }
                    if (list.isEmpty) return emptyPage(kDiscountsEmpty);
                    return ListView(padding: pagePad(context), children: [
                      for (final d in list)
                        Card(
                          child: ResTile(
                            title: Text(
                                '${d['discount_type'] == 'percentage' ? '${numOf(d['discount_value'])}%' : money(d['discount_value'])}   ${('${d['title'] ?? ''}').isEmpty ? '' : '• ${d['title']}'}',
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                '${storeNo(s.restaurants.where((x) => x['id'] == d['restaurant_id']).firstOrNull)} ${_rname(s.restaurants, d['restaurant_id'])}  •  ${('${d['menu_item_ids'] ?? ''}').isEmpty ? kAllProducts : '${'${d['menu_item_ids']}'.split(',').length} منتج'}  •  ${_when(d)}  •  ${d['funded_by'] == 'platform' ? kFundedBySahabaShort : kFundedByStoreShort}  •  $kSourceLabel: ${_source(d)}${d['min_order_amount'] == null ? '' : '  •  حد أدنى ${money(d['min_order_amount'])}'}${d['max_discount_amount'] == null ? '' : '  •  أقصى خصم ${money(d['max_discount_amount'])}'}'),
                            actions: [
                              OfferStatusChip(phase: _phase(d, now)),
                              OfferActiveSwitch(
                                phase: _phase(d, now),
                                onChanged: (v) => _toggle(context, d, v),
                              ),
                              IconButton(onPressed: () => _edit(context, s, d), icon: const Icon(Icons.edit_outlined)),
                              IconButton(onPressed: () => _del(context, d), icon: const Icon(Icons.delete_outline)),
                            ],
                          ),
                        ),
                    ]);
                  },
                ),
              ),
            ]),
          );
        },
      );

  Future<void> _toggle(BuildContext context, Map<String, dynamic> d, bool v) async {
    final res = await context.read<DiscountsCubit>().toggleActive(d['id'] as String, v);
    if (res != null && context.mounted) toast(context, res.$1, error: res.$2);
  }
}
