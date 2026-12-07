import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';

/// Discounts: a percentage or fixed amount off the item price, for all restaurants or one restaurant
/// (the whole menu or chosen items). The customer site shows a badge on the restaurant card and the
/// old price struck through next to the new one. Everything is read from the backend.
class DiscountsPage extends StatefulWidget {
  const DiscountsPage({super.key});
  @override
  State<DiscountsPage> createState() => _DiscountsPageState();
}

class _DiscountsPageState extends State<DiscountsPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid; // list filter: null = all
  String _q = '';
  Future<List<Map<String, dynamic>>>? _f;

  @override
  void initState() {
    super.initState();
    Api.i.list('restaurants').then((r) {
      if (mounted) setState(() => _rs = r);
    }).catchError((e) {
      if (mounted) toast(context, errText(e), error: true);
    });
    _load();
  }

  // The list always loads everything (a discount for all restaurants has no restaurant), then filters here.
  void _load() => setState(() => _f = Api.i.list('discounts'));

  Future<bool> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      Api.i.clearCache();
      _load();
      return true;
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return false;
    }
  }

  String _rname(dynamic id) =>
      id == null ? kAllStores : _rs.firstWhere((r) => r['id'] == id, orElse: () => {'name': '-'})['name'] as String;

  /// مصدر الخصم ومين عمله. الـAPI بيرجّع source/source_store_name/
  /// source_store_phone من سجل التدقيق: التاجر بيكتب discount_created باسم
  /// merchant_dashboard، والأدمن باسم platform_admin.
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

  Future<void> _edit([Map<String, dynamic>? c, Map<String, dynamic>? draft]) async {
    final src = draft ?? c;
    String? rid = src == null ? _rid : src['restaurant_id'] as String?;
    final isNew = c == null;
    final title = TextEditingController(text: '${src?['title'] ?? ''}');
    final value = TextEditingController(text: src == null ? '' : '${numOf(src['discount_value'])}');
    final labelAr = TextEditingController(text: '${src?['label_ar'] ?? ''}');
    final labelEn = TextEditingController(text: '${src?['label_en'] ?? ''}');
    // badge background is kept as #RRGGBB plus an opacity slider (saved as #RRGGBBAA); the text color is never transparent
    final rawBg = '${src?['badge_color'] ?? ''}';
    final bgHex = TextEditingController(text: rawBg.length >= 7 ? rawBg.substring(0, 7) : '');
    var bgOpacity = rawBg.length == 9 ? ((int.tryParse(rawBg.substring(7, 9), radix: 16) ?? 255) / 255 * 100).roundToDouble() : 100.0;
    final fgHex = TextEditingController(text: '${src?['badge_text_color'] ?? ''}');
    var type = '${src?['discount_type'] ?? 'percentage'}';
    var active = src?['is_active'] != false;
    final minOrder = TextEditingController(text: src?['min_order_amount'] == null ? '' : '${numOf(src?['min_order_amount'])}');
    final maxDisc = TextEditingController(text: src?['max_discount_amount'] == null ? '' : '${numOf(src?['max_discount_amount'])}');
    var fundedBy = '${src?['funded_by'] ?? 'restaurant'}';
    DateTime? starts = src?['starts_at'] == null ? null : DateTime.tryParse('${src!['starts_at']}')?.toLocal();
    DateTime? ends = src?['ends_at'] == null ? null : DateTime.tryParse('${src!['ends_at']}')?.toLocal();
    final chosen = <String>{
      for (final x in '${src?['menu_item_ids'] ?? ''}'.split(',')) if (x.trim().isNotEmpty) x.trim()
    };
    var wholeMenu = chosen.isEmpty;
    List<Map<String, dynamic>> items = [];
    String? itemsFor;
    bool loadingItems = false;
    var itemQ = '';

    String? check() {
      final v = num.tryParse(value.text.trim());
      if (v == null || v <= 0) return kDiscountValueEmpty;
      if (type == 'percentage' && v > 99) return kPercentRangeInvalid;
      for (final c in [minOrder, maxDisc]) {
        final t = c.text.trim();
        if (t.isNotEmpty && ((num.tryParse(t) ?? 0) <= 0)) return kDiscountLimitsInvalid;
      }
      if (starts != null && ends != null && !ends!.isAfter(starts!)) return kEndAfterStart;
      if (rid != null && !wholeMenu && chosen.isEmpty) return kDiscountProductsRequired;
      final bgErr = BadgeStyleControls.colorError(bgHex.text, kBadgeColor);
      if (bgErr != null) return bgErr;
      final fgErr = BadgeStyleControls.colorError(fgHex.text, kTextColor);
      if (fgErr != null) return fgErr;
      return null;
    }

    final ok = await showDialogChecked(
      check,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          if (rid != null && itemsFor != rid && !loadingItems) {
            loadingItems = true;
            final want = rid!;
            Api.i.list('items', query: {'restaurant_id': want}).then((r) {
              items = r;
              itemsFor = want;
              loadingItems = false;
              if (ctx.mounted) set(() {});
            }).catchError((_) {
              loadingItems = false;
              itemsFor = want;
              if (ctx.mounted) set(() {});
            });
          }
          final shownItems = itemQ.trim().isEmpty
              ? items
              : items.where((it) => '${it['name'] ?? ''}'.toLowerCase().contains(itemQ.trim().toLowerCase())).toList();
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
                    if (d != null) set(() => put(DateTime(d.year, d.month, d.day, label == kEnds ? 23 : 0, label == kEnds ? 59 : 0)));
                  },
                  child: const Text(kPickDate),
                ),
                if (v != null) IconButton(onPressed: () => set(() => put(null)), icon: const Icon(Icons.close, size: 18)),
              ]);
          return AlertDialog(
            title: Text(isNew ? kDiscountNew : kDiscountEdit),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  DSection(kDiscount, Icons.local_offer_outlined, [
                    if (isNew) ...[
                      const Text(kIncludes, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      RestaurantPicker(
                        restaurants: _rs,
                        value: rid,
                        onChanged: (v) => set(() {
                          rid = v;
                          itemQ = '';
                          if (v == null) {
                            wholeMenu = true;
                            chosen.clear();
                          }
                        }),
                      ),
                    ] else
                      Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('يشمل: ${_rname(rid)}', style: const TextStyle(fontWeight: FontWeight.bold))),
                    const SizedBox(height: 8),
                    TextField(controller: title, decoration: const InputDecoration(labelText: kInternalNameOptional)),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'percentage', label: Text(kPercentLabel)),
                        ButtonSegment(value: 'fixed_amount', label: Text(kFixedAmount)),
                      ],
                      selected: {type},
                      onSelectionChanged: (s) => set(() => type = s.first),
                    ),
                    const SizedBox(height: 4),
                    numField(value, type == 'percentage' ? kDiscountPercent : kDiscountFixedPerItem),
                    DropdownButtonFormField<String>(
                      initialValue: fundedBy,
                      isExpanded: true,
                      decoration: InputDecoration(label: fieldLabel(kDiscountFundedBy, kDiscountFundedByTip)),
                      items: const [
                        DropdownMenuItem<String>(value: 'restaurant', child: Text(kFundedByStore)),
                        DropdownMenuItem<String>(value: 'platform', child: Text(kFundedBySahaba)),
                      ],
                      onChanged: (v) => set(() => fundedBy = v ?? 'restaurant'),
                    ),
                  ], step: 1),
                  DSection(kNavGroupProducts, Icons.restaurant_menu_outlined, [
                        if (rid == null)
                          const Text(kDiscountAllStoresTip, style: TextStyle(fontSize: 12.5))
                        else ...[
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(value: true, label: Text(kAllProducts)),
                              ButtonSegment(value: false, label: Text(kSelectedProducts)),
                            ],
                            selected: {wholeMenu},
                            onSelectionChanged: (s) => set(() => wholeMenu = s.first),
                          ),
                          if (!wholeMenu) ...[
                            const SizedBox(height: 8),
                            if (itemsFor != rid)
                              const Padding(padding: EdgeInsets.all(8), child: Center(child: CircularProgressIndicator()))
                            else if (items.isEmpty)
                              const Padding(padding: EdgeInsets.all(8), child: Text(kStoreNoProducts))
                            else ...[
                              TextField(
                                onChanged: (v) => set(() => itemQ = v),
                                decoration: const InputDecoration(
                                    hintText: kSearchProducts,
                                    prefixIcon: Icon(Icons.search, size: 20),
                                    isDense: true,
                                    border: OutlineInputBorder()),
                              ),
                              const SizedBox(height: 6),
                              Row(children: [
                                Expanded(
                                    child: Text('مختار ${chosen.length} من ${items.length}',
                                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700))),
                                TextButton(
                                    onPressed: () => set(() => chosen.addAll(items.map((it) => it['id'] as String))),
                                    child: const Text(kSelectAll)),
                                TextButton(onPressed: () => set(() => chosen.clear()), child: const Text(kClear)),
                              ]),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 220),
                                child: ListView(shrinkWrap: true, children: [
                                  for (final it in shownItems)
                                    CheckboxListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      title: Text('${it['name']}'),
                                      value: chosen.contains(it['id']),
                                      onChanged: (v) => set(() => v == true ? chosen.add(it['id'] as String) : chosen.remove(it['id'])),
                                    ),
                                  if (shownItems.isEmpty)
                                    const Padding(
                                        padding: EdgeInsets.all(8),
                                        child: Text(kNoProductByName, style: TextStyle(color: Colors.grey))),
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
                        const SizedBox(height: 6),
                        when(kStarts, starts, (v) => starts = v),
                        when(kEnds, ends, (v) => ends = v),
                      ], collapsed: true,
                      hint: kDiscountConditionsTip),
                  DSection(kBadge, Icons.style_outlined, [
                        TextField(controller: labelAr, decoration: const InputDecoration(labelText: kBadgeTextArAuto)),
                        TextField(controller: labelEn, decoration: const InputDecoration(labelText: kBadgeTextEn)),
                        const SizedBox(height: 10),
                        BadgeStyleControls(
                          previewText: labelAr.text.trim().isEmpty ? kAuditEntityDiscount : labelAr.text.trim(),
                          bgColor: bgHex,
                          bgOpacity: bgOpacity,
                          onBgOpacity: (v) => set(() => bgOpacity = v),
                          textColor: fgHex,
                          defaultBgHex: '#CFFF04',
                          defaultFgHex: '#16200A',
                          bgPresets: const ['#CFFF04', '#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#8E24AA', '#212121'],
                          fgPresets: const ['#16200A', '#FFFFFF', '#000000', '#E53935', '#1E88E5', '#FDD835'],
                          onChanged: () => set(() {}),
                        ),
                      ], collapsed: true,
                      hint: kBadgeTextAutoTip),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text(kEnabled), value: active, onChanged: (v) => set(() => active = v)),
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
    );
    if (ok != true) return;
    final bad = check();
    if (bad != null) {
      toast(context, bad, error: true);
      return;
    }
    final body = <String, dynamic>{
      'title': title.text.trim(),
      'discount_type': type,
      'discount_value': num.parse(value.text.trim()),
      'menu_item_ids': (rid == null || wholeMenu) ? null : chosen.join(','),
      'label_ar': labelAr.text.trim(),
      'label_en': labelEn.text.trim(),
      'badge_color': BadgeStyleControls.finalBg(bgHex.text, bgOpacity, '#CFFF04'),
      'badge_text_color': BadgeStyleControls.finalFg(fgHex.text)?.toUpperCase(),
      'starts_at': starts?.toUtc().toIso8601String(),
      'ends_at': ends?.toUtc().toIso8601String(),
      'is_active': active,
      'funded_by': fundedBy,
      'min_order_amount': minOrder.text.trim().isEmpty ? null : num.parse(minOrder.text.trim()),
      'max_discount_amount': maxDisc.text.trim().isEmpty ? null : num.parse(maxDisc.text.trim()),
    };
    final okSave = await _guard(() async {
      if (isNew) {
        await Api.i.create('discounts', {'restaurant_id': rid, ...body});
      } else {
        await Api.i.update('discounts', c['id'] as String, body);
      }
    }, done: kSaved);
    if (!okSave && mounted) _edit(c, {'restaurant_id': rid, ...body});
  }

  Future<void> _del(Map<String, dynamic> c) async {
    if (!await confirmDialog(context, kDiscountDeleteConfirm, ok: kClear)) return;
    _guard(() => Api.i.remove('discounts', c['id'] as String), done: kDeleted);
  }

  Future<void> _reload() async {
    Api.i.clearCache();
    _load();
    try {
      await _f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return PullToRefresh(
      onRefresh: _reload,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(kNavDiscounts, actions: [
          infoTip(
              kDiscountsIntroTip),
          SearchBox(hint: kDiscountsSearchHint, onChanged: (v) => setState(() => _q = v)),
          RestaurantPicker(
              restaurants: _rs,
              value: _rid,
              onChanged: (v) => setState(() => _rid = v)),
          const SizedBox(width: 8),
          IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: kRefresh),
          FilledButton.icon(onPressed: _rs.isEmpty ? null : () => _edit(), icon: const Icon(Icons.add), label: const Text(kAuditEntityDiscount)),
        ]),
        Expanded(
          child: Loader<List<Map<String, dynamic>>>(
            future: _f,
            onRetry: _load,
            builder: (all) {
              // a restaurant filter also shows the discounts that cover every restaurant
              var list = _rid == null ? all : all.where((d) => d['restaurant_id'] == null || d['restaurant_id'] == _rid).toList();
              if (_q.trim().isNotEmpty) {
                list = list.where((d) {
                  final r = _rs.where((x) => x['id'] == d['restaurant_id']);
                  return '${d['title'] ?? ''}'.toLowerCase().contains(_q.trim().toLowerCase()) ||
                      (r.isNotEmpty && storeMatches(r.first, _q));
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
                          '${storeNo(_rs.where((x) => x['id'] == d['restaurant_id']).firstOrNull)} ${_rname(d['restaurant_id'])}  •  ${('${d['menu_item_ids'] ?? ''}').isEmpty ? kAllProducts : '${'${d['menu_item_ids']}'.split(',').length} منتج'}  •  ${_when(d)}  •  ${d['funded_by'] == 'platform' ? kFundedBySahabaShort : kFundedByStoreShort}  •  $kSourceLabel: ${_source(d)}${d['min_order_amount'] == null ? '' : '  •  حد أدنى ${money(d['min_order_amount'])}'}${d['max_discount_amount'] == null ? '' : '  •  أقصى خصم ${money(d['max_discount_amount'])}'}'),
                      actions: [
                        Switch(
                          value: d['is_active'] == true,
                          onChanged: (v) => _guard(() => Api.i.update('discounts', d['id'] as String, {'is_active': v})),
                        ),
                        IconButton(onPressed: () => _edit(d), icon: const Icon(Icons.edit_outlined)),
                        IconButton(onPressed: () => _del(d), icon: const Icon(Icons.delete_outline)),
                      ],
                    ),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}
