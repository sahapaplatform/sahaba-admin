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
      id == null ? 'كل المطاعم' : _rs.firstWhere((r) => r['id'] == id, orElse: () => {'name': '-'})['name'] as String;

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
    final hexRe = RegExp(r'^#[0-9a-fA-F]{6}$');
    var type = '${src?['discount_type'] ?? 'percentage'}';
    var active = src?['is_active'] != false;
    DateTime? starts = src?['starts_at'] == null ? null : DateTime.tryParse('${src!['starts_at']}')?.toLocal();
    DateTime? ends = src?['ends_at'] == null ? null : DateTime.tryParse('${src!['ends_at']}')?.toLocal();
    final chosen = <String>{
      for (final x in '${src?['menu_item_ids'] ?? ''}'.split(',')) if (x.trim().isNotEmpty) x.trim()
    };
    var wholeMenu = chosen.isEmpty;
    List<Map<String, dynamic>> items = [];
    String? itemsFor;
    bool loadingItems = false;

    String? check() {
      final v = num.tryParse(value.text.trim());
      if (v == null || v <= 0) return 'اكتب قيمة الخصم';
      if (type == 'percentage' && v > 99) return 'النسبة لازم تكون من 1 لـ 99';
      if (starts != null && ends != null && !ends!.isAfter(starts!)) return 'تاريخ النهاية لازم يكون بعد البداية';
      if (rid != null && !wholeMenu && chosen.isEmpty) return 'اختار منتج واحد على الأقل أو خلّيه على كل المنيو';
      if (bgHex.text.trim().isNotEmpty && !hexRe.hasMatch(bgHex.text.trim())) return 'لون الشارة: اكتب كود زي #CFFF04 أو اختار من الألوان';
      if (fgHex.text.trim().isNotEmpty && !hexRe.hasMatch(fgHex.text.trim())) return 'لون النص: اكتب كود زي #16200A أو اختار من الألوان';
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
          Color hexColor(String h, Color d) => hexRe.hasMatch(h.trim()) ? Color(int.parse('FF${h.trim().substring(1)}', radix: 16)) : d;
          Color previewBg() => hexColor(bgHex.text, const Color(0xFFCFFF04)).withValues(alpha: bgOpacity / 100);
          Color previewFg() => hexColor(fgHex.text, const Color(0xFF16200A));
          Widget swatches(TextEditingController c, List<String> colors, void Function(void Function()) st) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Wrap(spacing: 10, runSpacing: 10, children: [
                  for (final h in colors)
                    InkWell(
                      onTap: () => st(() => c.text = h),
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Color(int.parse('FF${h.substring(1)}', radix: 16)),
                          shape: BoxShape.circle,
                          border: Border.all(color: c.text.trim().toUpperCase() == h ? Colors.black : Colors.black26, width: c.text.trim().toUpperCase() == h ? 3 : 1),
                        ),
                      ),
                    ),
                ]),
              );
          return AlertDialog(
            title: Text(isNew ? 'خصم جديد' : 'تعديل الخصم'),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (isNew)
                    DropdownButtonFormField<String?>(
                      initialValue: rid,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'يشمل'),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('كل المطاعم')),
                        for (final r in _rs) DropdownMenuItem<String?>(value: r['id'] as String, child: Text('${r['name']}')),
                      ],
                      onChanged: (v) => set(() {
                        rid = v;
                        if (v == null) {
                          wholeMenu = true;
                          chosen.clear();
                        }
                      }),
                    )
                  else
                    Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('يشمل: ${_rname(rid)}', style: const TextStyle(fontWeight: FontWeight.bold))),
                  TextField(controller: title, decoration: const InputDecoration(labelText: 'اسم داخلي (اختياري)')),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'percentage', label: Text('نسبة %')),
                      ButtonSegment(value: 'fixed_amount', label: Text('مبلغ ثابت')),
                    ],
                    selected: {type},
                    onSelectionChanged: (s) => set(() => type = s.first),
                  ),
                  numField(value, type == 'percentage' ? 'نسبة الخصم (1 - 99)' : 'قيمة الخصم من سعر كل منتج (ج.م)'),
                  const SizedBox(height: 8),
                  if (rid == null)
                    const Text('الخصم هيتطبق على كل منتجات كل المطاعم.', style: TextStyle(fontSize: 12))
                  else ...[
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('كل المنيو')),
                        ButtonSegment(value: false, label: Text('منتجات مختارة')),
                      ],
                      selected: {wholeMenu},
                      onSelectionChanged: (s) => set(() => wholeMenu = s.first),
                    ),
                    if (!wholeMenu) ...[
                      const SizedBox(height: 4),
                      if (itemsFor != rid)
                        const Padding(padding: EdgeInsets.all(8), child: Center(child: CircularProgressIndicator()))
                      else if (items.isEmpty)
                        const Padding(padding: EdgeInsets.all(8), child: Text('المطعم ده مفيهوش منتجات'))
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: ListView(shrinkWrap: true, children: [
                            for (final it in items)
                              CheckboxListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text('${it['name']}'),
                                value: chosen.contains(it['id']),
                                onChanged: (v) => set(() => v == true ? chosen.add(it['id'] as String) : chosen.remove(it['id'])),
                              ),
                          ]),
                        ),
                    ],
                  ],
                  const SizedBox(height: 8),
                  when('يبدأ', starts, (v) => starts = v),
                  when('ينتهي', ends, (v) => ends = v),
                  TextField(controller: labelAr, decoration: const InputDecoration(labelText: 'نص الشارة بالعربي (فاضي = تلقائي)')),
                  TextField(controller: labelEn, decoration: const InputDecoration(labelText: 'نص الشارة بالإنجليزي (فاضي = تلقائي)')),
                  const SizedBox(height: 10),
                  const Text('لون الشارة', style: TextStyle(fontWeight: FontWeight.w700)),
                  const Text('فاضي = الليموني الافتراضي', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 6),
                  swatches(bgHex, const ['#CFFF04', '#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#8E24AA', '#212121'], set),
                  TextField(controller: bgHex, textDirection: TextDirection.ltr, onChanged: (_) => set(() {}), decoration: const InputDecoration(labelText: 'كود لون الشارة (#RRGGBB)')),
                  Row(children: [
                    Expanded(child: Slider(value: bgOpacity, min: 0, max: 100, divisions: 20, label: '${bgOpacity.round()}%', onChanged: (v) => set(() => bgOpacity = v))),
                    SizedBox(width: 90, child: Text('الشفافية ${bgOpacity.round()}%', style: const TextStyle(fontSize: 12))),
                  ]),
                  const SizedBox(height: 6),
                  const Text('لون النص جوه الشارة', style: TextStyle(fontWeight: FontWeight.w700)),
                  const Text('فاضي = الغامق الافتراضي. الشفافية بتأثر على لون الشارة بس، مش على النص.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 6),
                  swatches(fgHex, const ['#16200A', '#FFFFFF', '#000000', '#E53935', '#1E88E5', '#FDD835'], set),
                  TextField(controller: fgHex, textDirection: TextDirection.ltr, onChanged: (_) => set(() {}), decoration: const InputDecoration(labelText: 'كود لون النص (#RRGGBB)')),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: previewBg(), borderRadius: BorderRadius.circular(9)),
                      child: Text(labelAr.text.trim().isEmpty ? 'خصم' : labelAr.text.trim(), style: TextStyle(color: previewFg(), fontWeight: FontWeight.w800)),
                    ),
                  ),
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
      'badge_color': () {
        final h = bgHex.text.trim().toUpperCase();
        if (bgOpacity >= 100) return h.isEmpty ? null : h;
        return (h.isEmpty ? '#CFFF04' : h) + (bgOpacity / 100 * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
      }(),
      'badge_text_color': fgHex.text.trim().isEmpty ? null : fgHex.text.trim().toUpperCase(),
      'starts_at': starts?.toUtc().toIso8601String(),
      'ends_at': ends?.toUtc().toIso8601String(),
      'is_active': active,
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
              final list = _rid == null ? all : all.where((d) => d['restaurant_id'] == null || d['restaurant_id'] == _rid).toList();
              if (list.isEmpty) return emptyPage('مفيش خصومات');
              return ListView(padding: pagePad(context), children: [
                for (final d in list)
                  Card(
                    child: ResTile(
                      title: Text(
                          '${d['discount_type'] == 'percentage' ? '${numOf(d['discount_value'])}%' : money(d['discount_value'])}   ${('${d['title'] ?? ''}').isEmpty ? '' : '• ${d['title']}'}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${_rname(d['restaurant_id'])}  •  ${('${d['menu_item_ids'] ?? ''}').isEmpty ? 'كل المنيو' : '${'${d['menu_item_ids']}'.split(',').length} منتج'}  •  ${_when(d)}'),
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
