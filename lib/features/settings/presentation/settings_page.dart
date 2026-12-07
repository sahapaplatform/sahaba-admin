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
      toast(context, kSettingsNumbersInvalid, error: true);
      return;
    }
    if (!_validNum(_gwPct.text.trim()) || !_validNum(_gwFixed.text.trim())) {
      toast(context, kSettingsGatewayFeeInvalid, error: true);
      return;
    }
    final secs = int.tryParse(_offerSecs.text.trim());
    if (secs == null || secs < 30 || secs > 900) {
      toast(context, kSettingsOfferSecondsInvalid, error: true);
      return;
    }
    final locSecs = int.tryParse(_locSecs.text.trim());
    if (locSecs == null || locSecs < 15 || locSecs > 300) {
      toast(context, kSettingsLocationIntervalInvalid, error: true);
      return;
    }
    final sup = _support.text.trim().replaceAll(RegExp(r'[\s+]'), '');
    if (sup.isNotEmpty && !RegExp(r'^\d{10,15}$').hasMatch(sup)) {
      toast(context, kSettingsSupportPhoneInvalid, error: true);
      return;
    }
    final seen = <int>{};
    for (final r in _rows) {
      if (r.govId == null || !_validNum(r.pct.text.trim()) || !_validNum(r.fixed.text.trim())) {
        toast(context, kSettingsGovernorateRowIncomplete, error: true);
        return;
      }
      if (!seen.add(r.govId!)) {
        toast(context, kSettingsGovernorateDuplicate, error: true);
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
      if (mounted) toast(context, kSettingsSaved);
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
            decoration: const InputDecoration(labelText: kGovernorate),
            items: [
              for (final g in items)
                DropdownMenuItem<int>(value: g['id'] as int, child: Text('${g['name_ar']}')),
            ],
            onChanged: (v) => setState(() => r.govId = v),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(flex: 3, child: numField(r.pct, kPercentLabelFull)),
        const SizedBox(width: 10),
        Expanded(flex: 3, child: numField(r.fixed, kFixedEgp)),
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
      PageHeader(kNavCustomerFees, actions: [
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
                kSettingsCustomerFeeDefault,
                kSettingsCustomerFeeTip,
                [
                  Row(children: [
                    Expanded(child: numField(_custPct, kPercentLabelFull)),
                    const SizedBox(width: 12),
                    Expanded(child: numField(_custFixed, kFixedAmountEgp)),
                  ]),
                ],
              ),
              _card(
                kSettingsGatewayFeeTitle,
                kSettingsGatewayFeeTip,
                [
                  Row(children: [
                    Expanded(child: numField(_gwPct, kPercentLabelFull)),
                    const SizedBox(width: 12),
                    Expanded(child: numField(_gwFixed, kFixedAmountEgp)),
                  ]),
                ],
              ),
              _card(
                kSettingsPerGovernorateFees,
                kSettingsPerGovernorateTip,
                [
                  for (var i = 0; i < _rows.length; i++) _govRow(i),
                  TextButton.icon(
                    onPressed: () => setState(() => _rows.add(_GovFeeRow())),
                    icon: const Icon(Icons.add),
                    label: const Text(kSettingsAddGovernorate),
                  ),
                ],
              ),
              _card(
                kSettingsOfferSecondsTitle,
                kSettingsOfferSecondsTip,
                [numField(_offerSecs, kSettingsOfferSecondsLabel)],
              ),
              _card(
                kSettingsCourierLocationTitle,
                kSettingsCourierLocationTip,
                [numField(_locSecs, kSettingsLocationIntervalLabel)],
              ),
              _card(
                kSettingsCourierSupportPhone,
                kSettingsSupportPhoneTip,
                [TextField(controller: _support, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: kSettingsSupportPhoneHint))],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(_busy ? kSaving : kSettingsSave),
              ),
              const SizedBox(height: 24),
            ]);
          },
        ),
      ),
    ]);
  }
}
