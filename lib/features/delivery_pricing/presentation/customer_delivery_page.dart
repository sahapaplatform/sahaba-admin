import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/customer_delivery_repo.dart';

/// سعر توصيل سحابة: اللي العميل بيدفعه لما سحابة هي اللي بتوصّل، لكل محافظة.
///
/// ده سعر العميل بس. أجر المندوب (`courier_pay:*`) في شاشة تانية بحساب تاني —
/// مفيش أي جمع أو طرح بينهم هنا.
class CustomerDeliveryPage extends StatefulWidget {
  const CustomerDeliveryPage({super.key, this.repo = const ApiCustomerDeliveryRepo()});
  final CustomerDeliveryRepo repo;

  @override
  State<CustomerDeliveryPage> createState() => _CustomerDeliveryPageState();
}

class _CustomerDeliveryPageState extends State<CustomerDeliveryPage> {
  late Future<CustomerDeliverySnapshot> _future;
  final _maxKm = TextEditingController();
  final _defBase = TextEditingController();
  final _defPerKm = TextEditingController();
  final _rows = <int, _RateCtrls>{};
  bool _seeded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = widget.repo.load();
  }

  @override
  void dispose() {
    _maxKm.dispose();
    _defBase.dispose();
    _defPerKm.dispose();
    for (final r in _rows.values) {
      r.dispose();
    }
    super.dispose();
  }

  void _reload() => setState(() {
        _seeded = false;
        _future = widget.repo.load();
      });

  /// تملّى الخانات مرة واحدة: كل محافظة بتاخد قيمتها لو موجودة، وإلا الافتراضي.
  void _seed(CustomerDeliverySnapshot s) {
    if (_seeded) return;
    _seeded = true;
    _maxKm.text = s.maxKm;
    _defBase.text = s.def.base;
    _defPerKm.text = s.def.perKm;
    for (final g in s.govs) {
      final id = g['id'] as int;
      final rate = s.byGov[id] ?? s.def;
      _rows[id] = _RateCtrls()
        ..base.text = rate.base
        ..perKm.text = rate.perKm;
    }
  }

  CustomerDeliveryRate _rateOf(_RateCtrls c) =>
      (base: c.base.text.trim(), perKm: c.perKm.text.trim());

  Future<void> _save() async {
    if (_busy) return;
    final maxKm = _maxKm.text.trim();
    if (maxKm.isEmpty || num.tryParse(maxKm) == null) {
      toast(context, kCustomerDeliveryMaxKmInvalid, error: true);
      return;
    }
    for (final c in [_defBase, _defPerKm, ..._rows.values.expand((r) => [r.base, r.perKm])]) {
      final t = c.text.trim();
      if (t.isEmpty || num.tryParse(t) == null || num.parse(t) < 0) {
        toast(context, kCustomerDeliveryRateInvalid, error: true);
        return;
      }
    }
    setState(() => _busy = true);
    try {
      await widget.repo.save(
        maxKm: maxKm,
        def: (base: _defBase.text.trim(), perKm: _defPerKm.text.trim()),
        byGov: {for (final e in _rows.entries) e.key: _rateOf(e.value)},
      );
      if (!mounted) return;
      toast(context, kCustomerDeliverySaved);
    } catch (e) {
      if (!mounted) return;
      toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _numField(TextEditingController c, String label) => TextFormField(
        controller: c,
        textDirection: TextDirection.ltr,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      );

  Widget _card(String title, String tip, List<Widget> children) => Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.sizeMd)),
            const SizedBox(height: AppSpacing.xs),
            Text(tip, style: const TextStyle(fontSize: AppText.sizeXs, height: 1.5, color: kInkSoft)),
            const SizedBox(height: AppSpacing.md),
            ...children,
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader(kNavCustomerDelivery, actions: [
        IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
      ]),
      Expanded(
        child: Loader<CustomerDeliverySnapshot>(
          future: _future,
          onRetry: _reload,
          builder: (s) {
            _seed(s);
            return ListView(padding: pagePad(context, top: 16), children: [
              _card(kCustomerDeliveryTitle, kCustomerDeliveryTip, [
                SizedBox(width: 220, child: _numField(_maxKm, kCustomerDeliveryMaxKmLabel)),
              ]),
              _card(kCustomerDeliveryDefaultTitle, kCustomerDeliveryDefaultTip, [
                Row(children: [
                  Expanded(child: _numField(_defBase, kCustomerDeliveryBaseLabel)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _numField(_defPerKm, kCustomerDeliveryPerKmLabel)),
                ]),
              ]),
              _card(kCustomerDeliveryByGovTitle, kCustomerDeliveryByGovTip, [
                for (final g in s.govs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Row(children: [
                      Expanded(
                        flex: 4,
                        child: Text('${g['name_ar']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      Expanded(
                          flex: 3, child: _numField(_rows[g['id'] as int]!.base, kCustomerDeliveryBaseShort)),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                          flex: 3, child: _numField(_rows[g['id'] as int]!.perKm, kCustomerDeliveryPerKmShort)),
                    ]),
                  ),
              ]),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: _busy ? null : _save,
                  child: Text(_busy ? kSaving : kSave),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ]);
          },
        ),
      ),
    ]);
  }
}

class _RateCtrls {
  final base = TextEditingController();
  final perKm = TextEditingController();
  void dispose() {
    base.dispose();
    perKm.dispose();
  }
}
