import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// شاشة "أجر المندوب": أجر كل طلب من ٤ أجزاء، افتراضي لكل المحافظات + تجاوز لمحافظات معينة.
/// الأجزاء: سعر كيلو مسافة المندوب ← المتجر، رسم الاستلام، سعر كيلو المتجر ← العميل، رسم التوصيل.
/// الداتا: GET/PUT admin/courier-pay (جدول platform_settings، المفتاح courier_pay:default أو courier_pay:<id المحافظة>) + GET admin/governorates.
class CourierPayPage extends StatefulWidget {
  const CourierPayPage({super.key});
  @override
  State<CourierPayPage> createState() => _CourierPayPageState();
}

class _PayRow {
  int? govId; // null = الافتراضي
  bool saved;
  final pk = TextEditingController();
  final pf = TextEditingController();
  final dk = TextEditingController();
  final df = TextEditingController();
  _PayRow({this.govId, this.saved = false});
  void dispose() {
    pk.dispose();
    pf.dispose();
    dk.dispose();
    df.dispose();
  }

  void fill(Map v) {
    pk.text = '${v['per_km_pickup'] ?? ''}';
    pf.text = '${v['pickup_fee'] ?? ''}';
    dk.text = '${v['per_km_delivery'] ?? ''}';
    df.text = '${v['delivery_fee'] ?? ''}';
  }
}

class _CourierPayPageState extends State<CourierPayPage> {
  Future<void>? _f;
  final _def = _PayRow(saved: true);
  final List<_PayRow> _rows = [];
  List<Map<String, dynamic>> _govs = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _def.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _load() => setState(() => _f = _fetch());

  Future<void> _fetch() async {
    final g = await Api.i.get('governorates');
    final p = await Api.i.get('courier-pay');
    _govs = ((g as Map)['governorates'] as List).cast<Map<String, dynamic>>();
    for (final r in _rows) {
      r.dispose();
    }
    _rows.clear();
    for (final r in ((p as Map)['rows'] as List).cast<Map>()) {
      final key = '${r['key']}'.replaceFirst('courier_pay:', '');
      Map v;
      try {
        v = jsonDecode('${r['value']}') as Map;
      } catch (_) {
        continue;
      }
      if (key == 'default') {
        _def.fill(v);
      } else if (int.tryParse(key) != null) {
        _rows.add(_PayRow(govId: int.parse(key), saved: true)..fill(v));
      }
    }
  }

  static bool _ok(String t) => t.trim().isNotEmpty && num.tryParse(t.trim()) != null && num.parse(t.trim()) >= 0;

  Future<void> _save(_PayRow r) async {
    if (_busy) return;
    if (![r.pk, r.pf, r.dk, r.df].every((c) => _ok(c.text))) {
      toast(context, 'راجع الأرقام الأربعة: لازم 0 أو أكتر', error: true);
      return;
    }
    if (r.govId == null && !identical(r, _def)) {
      toast(context, 'اختار المحافظة الأول', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await Api.i.put('courier-pay', {
        'governorate': identical(r, _def) ? null : '${r.govId}',
        'pay': {
          'per_km_pickup': r.pk.text.trim(),
          'pickup_fee': r.pf.text.trim(),
          'per_km_delivery': r.dk.text.trim(),
          'delivery_fee': r.df.text.trim(),
        },
      });
      r.saved = true;
      if (mounted) toast(context, 'اتحفظ');
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(_PayRow r) async {
    if (r.saved && r.govId != null) {
      if (!await confirmDialog(context, 'مسح أجر المحافظة دي؟ هتاخد الأجر الافتراضي من النهارده. الطلبات اللي اتحسبت قبل كده مبتتغيرش.', ok: 'مسح')) return;
      try {
        await Api.i.del('courier-pay', {'governorate': '${r.govId}'});
      } catch (e) {
        if (mounted) toast(context, errText(e), error: true);
        return;
      }
    }
    setState(() {
      r.dispose();
      _rows.remove(r);
    });
  }

  Widget _fields(_PayRow r) => Wrap(spacing: 10, runSpacing: 6, children: [
        SizedBox(width: 190, child: numField(r.pk, 'كيلو: المندوب ← المتجر', tip: 'سعر الكيلو عن المسافة من مكان المندوب لحد المتجر (بتتحسب مرة واحدة وقت الإسناد).')),
        SizedBox(width: 150, child: numField(r.pf, 'رسم الاستلام', tip: 'مبلغ ثابت عن الاستلام من المتجر.')),
        SizedBox(width: 190, child: numField(r.dk, 'كيلو: المتجر ← العميل', tip: 'سعر الكيلو عن مسافة التوصيل للعميل.')),
        SizedBox(width: 150, child: numField(r.df, 'رسم التوصيل', tip: 'مبلغ ثابت عن التوصيل للعميل. مبيتدفعش في الطلب الفاشل بعد الاستلام.')),
      ]);

  Widget _card(String title, Widget head, _PayRow r, {String? help, bool canRemove = false}) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                if (help != null) infoTip(help),
              ])),
              if (canRemove) IconButton(onPressed: () => _remove(r), icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
            ]),
            head,
            const SizedBox(height: 8),
            _fields(r),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                  onPressed: _busy ? null : () => _save(r), icon: const Icon(Icons.save_outlined, size: 18), label: const Text('حفظ')),
            ),
          ]),
        ),
      );

  Widget _govCard(_PayRow r) {
    final taken = _rows.where((x) => x != r && x.govId != null).map((x) => x.govId).toSet();
    final items = _govs.where((g) => g['id'] == r.govId || !taken.contains(g['id'])).toList();
    return _card(
      'أجر محافظة',
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: DropdownButtonFormField<int>(
          initialValue: r.govId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'المحافظة'),
          items: [for (final g in items) DropdownMenuItem<int>(value: g['id'] as int, child: Text('${g['name_ar']}'))],
          onChanged: r.saved ? null : (v) => setState(() => r.govId = v),
        ),
      ),
      r,
      canRemove: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('أجر المندوب', actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      Expanded(
        child: Loader<void>(
          future: _f,
          onRetry: _load,
          builder: (_) => ListView(padding: pagePad(context, top: 8), children: [
            _card(
              'الأجر الافتراضي',
              const SizedBox.shrink(),
              _def,
              help:
                  'أجر الطلب المسلّم = (كيلو المندوب ← المتجر × السعر) + رسم الاستلام + (كيلو المتجر ← العميل × السعر) + رسم التوصيل. بيتحسب بالمحافظة اللي فيها المتجر وقت إسناد الطلب. أي محافظة ملهاش أجر خاص تحت بتاخد الافتراضي ده. التغيير بيسري على الطلبات الجديدة بس.',
            ),
            for (final r in _rows) _govCard(r),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _rows.add(_PayRow())),
                  icon: const Icon(Icons.add),
                  label: const Text('أجر مختلف لمحافظة'),
                ),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }
}
