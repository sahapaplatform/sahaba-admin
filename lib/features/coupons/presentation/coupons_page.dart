import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';
import '../../../core/widgets/forms.dart';

class CouponsPage extends StatefulWidget {
  const CouponsPage({super.key});
  @override
  State<CouponsPage> createState() => _CouponsPageState();
}

class _CouponsPageState extends State<CouponsPage> {
  List<Map<String, dynamic>> _rs = [];
  String? _rid;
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

  void _load() => setState(() => _f = Api.i.list('coupons', query: _rid == null ? null : {'restaurant_id': _rid!}));

  Future<bool> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      _load();
      return true;
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
      return false;
    }
  }

  String _rname(dynamic id) => _rs.firstWhere((r) => r['id'] == id, orElse: () => {'name': '-'})['name'] as String;

  Future<void> _edit([Map<String, dynamic>? c, Map<String, dynamic>? draft]) async {
    final src = draft ?? c;
    var rid = src?['restaurant_id'] as String? ?? _rid;
    final code = TextEditingController(text: '${src?['code'] ?? ''}');
    final value = TextEditingController(text: src == null ? '' : '${numOf(src['discount_value'])}');
    final minO = TextEditingController(text: src == null ? '0' : '${numOf(src['min_order_amount'])}');
    final limit = TextEditingController(text: src?['usage_limit'] == null ? '' : '${src!['usage_limit']}');
    var type = '${src?['discount_type'] ?? 'percentage'}';
    var active = src?['is_active'] != false;
    DateTime? exp = src?['expires_at'] == null ? null : DateTime.tryParse('${src!['expires_at']}')?.toLocal();
    final ok = await showDialogChecked(
      () {
        final v = num.tryParse(value.text.trim());
        final m = num.tryParse(minO.text.trim()) ?? 0;
        final lim = limit.text.trim().isEmpty ? null : int.tryParse(limit.text.trim());
        final bad = code.text.trim().length < 2 ||
            v == null ||
            v <= 0 ||
            (type == 'percentage' && v > 100) ||
            m < 0 ||
            (limit.text.trim().isNotEmpty && (lim == null || lim <= 0)) ||
            rid == null;
        return bad ? 'راجع البيانات: الكود، قيمة الخصم، المتجر' : null;
      },
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(c == null ? 'كوبون جديد' : 'تعديل الكوبون'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (c == null)
                  DropdownButtonFormField<String>(
                    initialValue: rid,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'المتجر'),
                    items: [for (final r in _rs) DropdownMenuItem(value: r['id'] as String, child: Text(storeLabel(r)))],
                    onChanged: (v) => rid = v,
                  ),
                TextField(controller: code, decoration: const InputDecoration(labelText: 'الكود (مثلاً SAVE10)')),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'percentage', label: Text('نسبة %')),
                    ButtonSegment(value: 'fixed_amount', label: Text('مبلغ ثابت')),
                  ],
                  selected: {type},
                  onSelectionChanged: (s) => set(() => type = s.first),
                ),
                numField(value, type == 'percentage' ? 'نسبة الخصم (1 - 100)' : 'قيمة الخصم (ج.م)'),
                numField(minO, 'أقل قيمة للطلب (ج.م)'),
                TextField(
                    controller: limit,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'أقصى عدد استخدامات (فاضي = مفتوح)')),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text(exp == null ? 'بدون تاريخ انتهاء' : 'ينتهي: ${dOnly(exp!.toIso8601String())}')),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: exp ?? DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now().subtract(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 3650)),
                      );
                      if (d != null) set(() => exp = DateTime(d.year, d.month, d.day, 23, 59));
                    },
                    child: const Text('اختيار تاريخ'),
                  ),
                  if (exp != null) IconButton(onPressed: () => set(() => exp = null), icon: const Icon(Icons.close, size: 18)),
                ]),
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('مفعّل'),
                    value: active,
                    onChanged: (v) => set(() => active = v)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final v = num.tryParse(value.text.trim());
    final m = num.tryParse(minO.text.trim()) ?? 0;
    final lim = limit.text.trim().isEmpty ? null : int.tryParse(limit.text.trim());
    final bad = code.text.trim().length < 2 ||
        v == null ||
        v <= 0 ||
        (type == 'percentage' && v > 100) ||
        m < 0 ||
        (limit.text.trim().isNotEmpty && (lim == null || lim <= 0)) ||
        rid == null;
    if (bad) {
      toast(context, 'راجع البيانات: الكود، قيمة الخصم، المتجر', error: true);
      return;
    }
    final body = {
      'code': code.text.trim().toUpperCase(),
      'discount_type': type,
      'discount_value': v,
      'min_order_amount': m,
      'usage_limit': lim,
      'expires_at': exp?.toUtc().toIso8601String(),
      'is_active': active,
    };
    final okSave = await _guard(() async {
      if (c == null) {
        await Api.i.create('coupons', {'restaurant_id': rid, ...body});
      } else {
        await Api.i.update('coupons', c['id'] as String, body);
      }
    }, done: 'اتحفظ');
    if (!okSave && mounted) {
      _edit(c, {'restaurant_id': rid, ...body});
    }
  }

  Future<void> _del(Map<String, dynamic> c) async {
    if (!await confirmDialog(context, 'مسح الكوبون ${c['code']}؟', ok: 'مسح')) return;
    _guard(() => Api.i.remove('coupons', c['id'] as String), done: 'اتمسح');
  }

  /// Pull-to-refresh: drop cached reads so the screen really refetches, then
  /// reload it and wait for the new data.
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
      PageHeader('الكوبونات', actions: [
        SearchBox(hint: 'ابحث بالكود أو رقم المتجر', onChanged: (v) => setState(() => _q = v)),
        RestaurantPicker(
            restaurants: _rs,
            value: _rid,
            onChanged: (v) {
              _rid = v;
              _load();
            }),
        const SizedBox(width: 8),
        IconButton(onPressed: () { Api.i.clearCache(); _load(); }, icon: const Icon(Icons.refresh), tooltip: 'تحديث'),
        FilledButton.icon(onPressed: _rs.isEmpty ? null : () => _edit(), icon: const Icon(Icons.add), label: const Text('كوبون')),
      ]),
      Expanded(
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: _load,
          builder: (all) {
            final list = _q.trim().isEmpty
                ? all
                : all.where((c) {
                    final r = _rs.where((x) => x['id'] == c['restaurant_id']);
                    return '${c['code']}'.toLowerCase().contains(_q.trim().toLowerCase()) ||
                        (r.isNotEmpty && storeMatches(r.first, _q));
                  }).toList();
            if (list.isEmpty) return emptyPage('مفيش كوبونات');
            return ListView(padding: pagePad(context), children: [
              for (final c in list)
                Card(
                  child: ResTile(
                    title: Text('${c['code']}   ${c['discount_type'] == 'percentage' ? '${numOf(c['discount_value'])}%' : money(c['discount_value'])}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${storeNo(_rs.where((x) => x['id'] == c['restaurant_id']).firstOrNull)} ${_rname(c['restaurant_id'])}  •  أقل طلب ${money(c['min_order_amount'])}  •  استخدام ${c['usage_count'] ?? 0}/${c['usage_limit'] ?? '∞'}  •  ${c['expires_at'] == null ? 'بدون تاريخ انتهاء' : 'ينتهي ${dOnly(c['expires_at'])}'}'),
                    actions: [
                      Switch(
                        value: c['is_active'] == true,
                        onChanged: (v) => _guard(() => Api.i.update('coupons', c['id'] as String, {'is_active': v})),
                      ),
                      IconButton(onPressed: () => _edit(c), icon: const Icon(Icons.edit_outlined)),
                      IconButton(onPressed: () => _del(c), icon: const Icon(Icons.delete_outline)),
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
