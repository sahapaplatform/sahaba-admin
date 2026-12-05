import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// شاشة "رسوم العميل" (الإعدادات): رسوم الخدمة اللي بيدفعها العميل في الـ checkout — دخل سحابة المباشر.
/// افتراضي عام + صفوف تجاوز لمحافظات معينة (المحافظة بتتحدد من المتجر اللي بيتطلب منه، db/016).
/// رسم بوابة الدفع بقى ليه افتراضي عام هنا كمان (٥ ديسمبر ٢٠٢٦): النسبة + المبلغ الثابت اللي بيتحمّلها المتجر على الطلبات الإلكترونية،
/// وأي متجر ليه إعداد خاص من فورمه بيغلب العام. الضريبة لسه بتتعيّن لكل متجر من فورمه بس.
/// الداتا: GET/PUT admin/settings (جدول platform_settings، db/015+016) + GET admin/governorates.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _GovFeeRow {
  int? govId;
  final pct = TextEditingController();
  final fixed = TextEditingController();
  void dispose() {
    pct.dispose();
    fixed.dispose();
  }
}

class _SettingsPageState extends State<SettingsPage> {
  Future<dynamic>? _f;
  bool _busy = false;
  final _custPct = TextEditingController();
  final _custFixed = TextEditingController();
  final _gwPct = TextEditingController();
  final _gwFixed = TextEditingController();
  final _offerSecs = TextEditingController();
  final _locSecs = TextEditingController();
  final _support = TextEditingController();
  bool _supportLoaded = false;
  final List<_GovFeeRow> _rows = [];
  List<Map<String, dynamic>> _govs = [];

  @override
  void initState() {
    super.initState();
    _load();
    Api.i.get('governorates').then((j) {
      if (mounted) {
        setState(() => _govs = ((j as Map)['governorates'] as List).cast<Map<String, dynamic>>());
      }
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _custPct.dispose();
    _custFixed.dispose();
    _gwPct.dispose();
    _gwFixed.dispose();
    _offerSecs.dispose();
    _locSecs.dispose();
    _support.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _load() => setState(() => _f = Api.i.get('settings'));

  static bool _validNum(String t) => t.isNotEmpty && num.tryParse(t) != null && num.parse(t) >= 0;

  Future<void> _save() async {
    if (_busy) return;
    if (!_validNum(_custPct.text.trim()) || !_validNum(_custFixed.text.trim())) {
      toast(context, 'راجع الأرقام: لازم تكون قيم صحيحة 0 أو أكتر', error: true);
      return;
    }
    if (!_validNum(_gwPct.text.trim()) || !_validNum(_gwFixed.text.trim())) {
      toast(context, 'راجع أرقام رسم بوابة الدفع: لازم تكون قيم صحيحة 0 أو أكتر', error: true);
      return;
    }
    final secs = int.tryParse(_offerSecs.text.trim());
    if (secs == null || secs < 30 || secs > 900) {
      toast(context, 'مدة عرض الطلب لازم تكون بين 30 و 900 ثانية', error: true);
      return;
    }
    final locSecs = int.tryParse(_locSecs.text.trim());
    if (locSecs == null || locSecs < 15 || locSecs > 300) {
      toast(context, 'فترة إرسال موقع المندوب لازم تكون بين 15 و 300 ثانية', error: true);
      return;
    }
    final sup = _support.text.trim().replaceAll(RegExp(r'[\s+]'), '');
    if (sup.isNotEmpty && !RegExp(r'^\d{10,15}$').hasMatch(sup)) {
      toast(context, 'رقم الدعم لازم أرقام بس مع كود الدولة (مثال 201151841722)', error: true);
      return;
    }
    final seen = <int>{};
    for (final r in _rows) {
      if (r.govId == null || !_validNum(r.pct.text.trim()) || !_validNum(r.fixed.text.trim())) {
        toast(context, 'كمّل كل صف محافظة: المحافظة + النسبة + الثابت', error: true);
        return;
      }
      if (!seen.add(r.govId!)) {
        toast(context, 'نفس المحافظة متكررة في أكتر من صف', error: true);
        return;
      }
    }
    setState(() => _busy = true);
    try {
      final byGov = {
        for (final r in _rows)
          '${r.govId}': {'pct': r.pct.text.trim(), 'fixed': r.fixed.text.trim()},
      };
      await Api.i.put('settings', {
        'fees.customer_pct': _custPct.text.trim(),
        'fees.customer_fixed': _custFixed.text.trim(),
        'fees.gateway_pct': _gwPct.text.trim(),
        'fees.gateway_fixed': _gwFixed.text.trim(),
        'fees.customer_by_gov': jsonEncode(byGov),
        'courier.offer_seconds': '$secs',
        'courier.location_seconds': '$locSecs',
        'support_whatsapp': _support.text.trim(),
      });
      if (mounted) toast(context, 'اتحفظت الإعدادات');
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _card(String title, String help, List<Widget> fields) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
              infoTip(help),
            ]),
            const SizedBox(height: 12),
            ...fields,
          ]),
        ),
      );

  Widget _govRow(int i) {
    final r = _rows[i];
    final taken = _rows.where((x) => x != r && x.govId != null).map((x) => x.govId).toSet();
    final items = _govs.where((g) => g['id'] == r.govId || !taken.contains(g['id'])).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Expanded(
          flex: 4,
          child: DropdownButtonFormField<int>(
            initialValue: r.govId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'المحافظة'),
            items: [
              for (final g in items)
                DropdownMenuItem<int>(value: g['id'] as int, child: Text('${g['name_ar']}')),
            ],
            onChanged: (v) => setState(() => r.govId = v),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(flex: 3, child: numField(r.pct, 'النسبة %')),
        const SizedBox(width: 10),
        Expanded(flex: 3, child: numField(r.fixed, 'ثابت (ج.م)')),
        IconButton(
          onPressed: () => setState(() {
            r.dispose();
            _rows.removeAt(i);
          }),
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('رسوم العميل', actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final rows = (j['settings'] as List).cast<Map>();
            final vals = {for (final r in rows) '${r['key']}': '${r['value']}'};
            if (_custPct.text.isEmpty) _custPct.text = vals['fees.customer_pct'] ?? '2';
            if (_custFixed.text.isEmpty) _custFixed.text = vals['fees.customer_fixed'] ?? '3';
            if (_gwPct.text.isEmpty) _gwPct.text = vals['fees.gateway_pct'] ?? '2.75';
            if (_gwFixed.text.isEmpty) _gwFixed.text = vals['fees.gateway_fixed'] ?? '3';
            if (_offerSecs.text.isEmpty) _offerSecs.text = vals['courier.offer_seconds'] ?? '180';
            if (_locSecs.text.isEmpty) _locSecs.text = vals['courier.location_seconds'] ?? '45';
            if (!_supportLoaded) {
              _supportLoaded = true;
              // القيمة بتتخزن نص في platform_settings؛ لو اتكتبت مرة كـ JSON string بترجع بين علامات تنصيص،
              // والتحقق تحت بيرفضها فيبقى الحفظ كله فاشل. بنشيل كل حاجة غير الأرقام وقت التحميل.
              _support.text = (vals['support_whatsapp'] ?? '').replaceAll(RegExp(r'[^0-9]'), '');
            }
            if (_rows.isEmpty && vals.containsKey('fees.customer_by_gov')) {
              try {
                final m = jsonDecode(vals['fees.customer_by_gov']!) as Map;
                m.forEach((k, v) {
                  final r = _GovFeeRow()
                    ..govId = int.tryParse('$k')
                    ..pct.text = '${(v as Map)['pct'] ?? ''}'
                    ..fixed.text = '${v['fixed'] ?? ''}';
                  if (r.govId != null) _rows.add(r);
                });
              } catch (_) {}
            }
            return ListView(padding: pagePad(context, top: 16), children: [
              _card(
                'رسوم الخدمة على العميل (الافتراضي)',
                'بتتضاف للعميل في الـ checkout على كل طلب (أي طريقة دفع). دي دخل سحابة المباشر وملهاش أي علاقة بكشف حساب المتجر. بتتطبق على أي محافظة ملهاش رسوم خاصة تحت.',
                [
                  Row(children: [
                    Expanded(child: numField(_custPct, 'النسبة %')),
                    const SizedBox(width: 12),
                    Expanded(child: numField(_custFixed, 'مبلغ ثابت (ج.م)')),
                  ]),
                ],
              ),
              _card(
                'رسوم بوابة الدفع (على المتجر)',
                'النسبة + المبلغ الثابت اللي بيتحملها المتجر على كل طلب إلكتروني (كارت أو محفظة) بيتسلّم، وبتتسجل على حسابه كبند «رسوم بوابة الدفع». دي مش دخل سحابة ولا بتتضاف على العميل. الافتراضي هنا بيتطبق على أي متجر ملهوش إعداد خاص في فورمه، وإعداد المتجر بيغلب. القيمة بتتطبق على الطلبات اللي بتتسلّم بعد الحفظ، مفيش تحصيل رجعي.',
                [
                  Row(children: [
                    Expanded(child: numField(_gwPct, 'النسبة %')),
                    const SizedBox(width: 12),
                    Expanded(child: numField(_gwFixed, 'مبلغ ثابت (ج.م)')),
                  ]),
                ],
              ),
              _card(
                'رسوم مختلفة لمحافظات معينة',
                'لو عايز رسوم العميل تختلف من محافظة للتانية (مثلاً الإسكندرية غير القاهرة). الرسوم بتتحدد بمحافظة المتجر اللي العميل بيطلب منه، وأي محافظة مش موجودة هنا بتاخد الافتراضي اللي فوق.',
                [
                  for (var i = 0; i < _rows.length; i++) _govRow(i),
                  TextButton.icon(
                    onPressed: () => setState(() => _rows.add(_GovFeeRow())),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة محافظة'),
                  ),
                ],
              ),
              _card(
                'مدة عرض الطلب على المندوب',
                'المندوب بيشوف العرض ويرنّ عليه المدة دي بالثواني (180 = 3 دقايق). لو ما قبلش أو ما ردش، العرض بيروح للمندوب اللي بعده.',
                [numField(_offerSecs, 'المدة بالثواني (30 - 900)')],
              ),
              _card(
                'موقع المندوب (للأدمن بس)',
                'وهو معاه طلب، التطبيق بيبعت موقعه كل كام ثانية، وبيقف أول ما الطلب يتقفل. بتشوفه من «مكانه» في شاشة المناديب. مش بيظهر للعميل ولا للمتجر. كل ما قللت الرقم بطارية وداتا أكتر.',
                [numField(_locSecs, 'كل كام ثانية (15 - 300)')],
              ),
              _card(
                'رقم دعم المندوبين (واتساب)',
                'الرقم اللي زر "تواصل مع الدعم" في تطبيق المندوب بيفتحه على واتساب. اكتبه بكود الدولة وأرقام بس. سيبه فاضي عشان تخفي الزر.',
                [TextField(controller: _support, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'مثال: 201151841722'))],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(_busy ? 'بيحفظ...' : 'حفظ الإعدادات'),
              ),
              const SizedBox(height: 24),
            ]);
          },
        ),
      ),
    ]);
  }
}
