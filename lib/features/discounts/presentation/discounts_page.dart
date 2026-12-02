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

/// قسم قابل للطي في فورم الخصم — نفس نمط أقسام فورم المتجر (عنوان + أيقونة + تلميح + سهم طي).
/// لما يتعمم على فورمز تانية يتنقل لـ core/widgets.
class _DSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final String? hint;
  final int? step;
  final bool collapsed;
  final List<Widget> children;
  const _DSection(this.title, this.icon, this.children, {this.hint, this.step, this.collapsed = false});
  @override
  State<_DSection> createState() => _DSectionState();
}

class _DSectionState extends State<_DSection> {
  late bool _open = !widget.collapsed;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: _open ? const EdgeInsets.fromLTRB(14, 12, 14, 6) : const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE7E1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              if (widget.step != null) ...[
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                  child: Text('${widget.step}',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
                const SizedBox(width: 8),
              ],
              Icon(widget.icon, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800))),
              if (widget.hint != null) infoTip(widget.hint!),
              Icon(_open ? Icons.expand_less : Icons.expand_more, color: Colors.grey.shade600),
            ]),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: 12),
          ...widget.children,
        ],
      ]),
    );
  }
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
      id == null ? 'كل المتاجر' : _rs.firstWhere((r) => r['id'] == id, orElse: () => {'name': '-'})['name'] as String;

  String _when(Map<String, dynamic> d) {
    final s = d['starts_at'], e = d['ends_at'];
    if (s == null && e == null) return 'بدون موعد';
    return '${s == null ? 'من الآن' : 'من ${dOnly(s)}'}  ${e == null ? 'بدون نهاية' : 'إلى ${dOnly(e)}'}';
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
      if (v == null || v <= 0) return 'اكتب قيمة الخصم';
      if (type == 'percentage' && v > 99) return 'النسبة لازم تكون من 1 لـ 99';
      for (final c in [minOrder, maxDisc]) {
        final t = c.text.trim();
        if (t.isNotEmpty && ((num.tryParse(t) ?? 0) <= 0)) return 'الحد الأدنى والحد الأقصى لازم يكونوا رقم أكبر من صفر (أو سيبهم فاضيين)';
      }
      if (starts != null && ends != null && !ends!.isAfter(starts!)) return 'تاريخ النهاية لازم يكون بعد البداية';
      if (rid != null && !wholeMenu && chosen.isEmpty) return 'اختار منتج واحد على الأقل أو خلّيه على كل المنتجات';
      final bgErr = BadgeStyleControls.colorError(bgHex.text, 'لون الشارة');
      if (bgErr != null) return bgErr;
      final fgErr = BadgeStyleControls.colorError(fgHex.text, 'لون النص');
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
                    if (d != null) set(() => put(DateTime(d.year, d.month, d.day, label == 'ينتهي' ? 23 : 0, label == 'ينتهي' ? 59 : 0)));
                  },
                  child: const Text('اختيار تاريخ'),
                ),
                if (v != null) IconButton(onPressed: () => set(() => put(null)), icon: const Icon(Icons.close, size: 18)),
              ]);
          return AlertDialog(
            title: Text(isNew ? 'خصم جديد' : 'تعديل الخصم'),
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _DSection('الخصم', Icons.local_offer_outlined, step: 1, children: [
                    if (isNew) ...[
                      const Text('يشمل', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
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
                    TextField(controller: title, decoration: const InputDecoration(labelText: 'اسم داخلي (اختياري)')),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'percentage', label: Text('نسبة %')),
                        ButtonSegment(value: 'fixed_amount', label: Text('مبلغ ثابت')),
                      ],
                      selected: {type},
                      onSelectionChanged: (s) => set(() => type = s.first),
                    ),
                    const SizedBox(height: 4),
                    numField(value, type == 'percentage' ? 'نسبة الخصم (1 - 99)' : 'قيمة الخصم من سعر كل منتج (ج.م)'),
                    DropdownButtonFormField<String>(
                      initialValue: fundedBy,
                      isExpanded: true,
                      decoration: InputDecoration(label: fieldLabel('صاحب الخصم', 'يحدد الشعار الذي يظهر على كارت الخصم داخل صفحة المطعم')),
                      items: const [
                        DropdownMenuItem<String>(value: 'restaurant', child: Text('المطعم (شعار المطعم)')),
                        DropdownMenuItem<String>(value: 'platform', child: Text('سحابة (شعار سحابة)')),
                      ],
                      onChanged: (v) => set(() => fundedBy = v ?? 'restaurant'),
                    ),
                  ]),
                  _DSection('المنتجات', Icons.restaurant_menu_outlined, step: 2,
                      hint: 'اختار منتجات معينة يتطبق عليها الخصم، أو خلّيه على كل المنتجات. في الأوردر الخصم بيتحسب على الأصناف المختارة بس.',
                      children: [
                        if (rid == null)
                          const Text('الخصم هيتطبق على كل منتجات كل المتاجر.', style: TextStyle(fontSize: 12.5))
                        else ...[
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(value: true, label: Text('كل المنتجات')),
                              ButtonSegment(value: false, label: Text('منتجات مختارة')),
                            ],
                            selected: {wholeMenu},
                            onSelectionChanged: (s) => set(() => wholeMenu = s.first),
                          ),
                          if (!wholeMenu) ...[
                            const SizedBox(height: 8),
                            if (itemsFor != rid)
                              const Padding(padding: EdgeInsets.all(8), child: Center(child: CircularProgressIndicator()))
                            else if (items.isEmpty)
                              const Padding(padding: EdgeInsets.all(8), child: Text('المتجر ده مفيهوش منتجات'))
                            else ...[
                              TextField(
                                onChanged: (v) => set(() => itemQ = v),
                                decoration: const InputDecoration(
                                    hintText: 'ابحث في المنتجات',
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
                                    child: const Text('اختيار الكل')),
                                TextButton(onPressed: () => set(() => chosen.clear()), child: const Text('مسح')),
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
                                        child: Text('مفيش منتج بالاسم ده', style: TextStyle(color: Colors.grey))),
                                ]),
                              ),
                            ],
                          ],
                        ],
                      ]),
                  _DSection('الشروط', Icons.rule_outlined, collapsed: true,
                      hint: 'شروط اختيارية: حد أدنى لإجمالي الأصناف عشان الخصم يتطبق، وحد أقصى لمبلغ الخصم في الطلب الواحد، ومواعيد بداية ونهاية.',
                      children: [
                        TextField(
                          controller: minOrder,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(label: fieldLabel('حد أدنى', 'اختياري: الخصم يتطبق بس لو إجمالي الأصناف وصل المبلغ ده (ج.م)')),
                        ),
                        TextField(
                          controller: maxDisc,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(label: fieldLabel('حد أقصى', 'اختياري: أكبر مبلغ يخصمه هذا الخصم من الطلب الواحد (ج.م)')),
                        ),
                        const SizedBox(height: 6),
                        when('يبدأ', starts, (v) => starts = v),
                        when('ينتهي', ends, (v) => ends = v),
                      ]),
                  _DSection('الشارة', Icons.style_outlined, collapsed: true,
                      hint: 'نص الشارة هو اللي العميل بيقراه على كارت المتجر وصفحته. فاضي = نص تلقائي من قيمة الخصم.',
                      children: [
                        TextField(controller: labelAr, decoration: const InputDecoration(labelText: 'نص الشارة بالعربي (فاضي = تلقائي)')),
                        TextField(controller: labelEn, decoration: const InputDecoration(labelText: 'نص الشارة بالإنجليزي (فاضي = تلقائي)')),
                        const SizedBox(height: 10),
                        BadgeStyleControls(
                          previewText: labelAr.text.trim().isEmpty ? 'خصم' : labelAr.text.trim(),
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
                      ]),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('مفعّل'), value: active, onChanged: (v) => set(() => active = v)),
                ]),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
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
    }, done: 'اتحفظ');
    if (!okSave && mounted) _edit(c, {'restaurant_id': rid, ...body});
  }

  Future<void> _del(Map<String, dynamic> c) async {
    if (!await confirmDialog(context, 'مسح الخصم؟', ok: 'مسح')) return;
    _guard(() => Api.i.remove('discounts', c['id'] as String), done: 'اتمسح');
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
        PageHeader('الخصومات', actions: [
          infoTip(
              'كل خصم مفعّل بيظهر كشارة على كارت المتجر وفي صفحته: أول 3 شارات بتظهر والباقي بيتلم في شارة "+N". نص الشارة اللي بتكتبه هو اللي العميل بيقراه، والخصم نفسه بيتطبق على أسعار الأصناف اللي تختارها (أو كل المنتجات). خانة "صاحب الخصم" تحدد الشعار على كارت الخصم داخل صفحة المطعم (شعار المطعم أو شعار سحابة).'),
          SearchBox(hint: 'ابحث بالعنوان أو رقم المتجر', onChanged: (v) => setState(() => _q = v)),
          RestaurantPicker(
              restaurants: _rs,
              value: _rid,
              onChanged: (v) => setState(() => _rid = v)),
          const SizedBox(width: 8),
          IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
          FilledButton.icon(onPressed: _rs.isEmpty ? null : () => _edit(), icon: const Icon(Icons.add), label: const Text('خصم')),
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
              if (list.isEmpty) return emptyPage('مفيش خصومات');
              return ListView(padding: pagePad(context), children: [
                for (final d in list)
                  Card(
                    child: ResTile(
                      title: Text(
                          '${d['discount_type'] == 'percentage' ? '${numOf(d['discount_value'])}%' : money(d['discount_value'])}   ${('${d['title'] ?? ''}').isEmpty ? '' : '• ${d['title']}'}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${storeNo(_rs.where((x) => x['id'] == d['restaurant_id']).firstOrNull)} ${_rname(d['restaurant_id'])}  •  ${('${d['menu_item_ids'] ?? ''}').isEmpty ? 'كل المنتجات' : '${'${d['menu_item_ids']}'.split(',').length} منتج'}  •  ${_when(d)}  •  ${d['funded_by'] == 'platform' ? 'ممول من سحابة' : 'ممول من المطعم'}${d['min_order_amount'] == null ? '' : '  •  حد أدنى ${money(d['min_order_amount'])}'}${d['max_discount_amount'] == null ? '' : '  •  أقصى خصم ${money(d['max_discount_amount'])}'}'),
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
