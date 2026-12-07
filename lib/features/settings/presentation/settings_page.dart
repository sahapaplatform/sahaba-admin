import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../state/settings_cubit.dart';

/// شاشة "رسوم العميل" (الإعدادات): رسوم الخدمة اللي بيدفعها العميل في الـ checkout — دخل سحابة المباشر.
/// افتراضي عام + صفوف تجاوز لمحافظات معينة (المحافظة بتتحدد من المتجر اللي بيتطلب منه، db/016).
/// رسم بوابة الدفع بقى ليه افتراضي عام هنا كمان (٥ ديسمبر ٢٠٢٦): النسبة + المبلغ الثابت اللي بيتحمّلها المتجر على الطلبات الإلكترونية،
/// وأي متجر ليه إعداد خاص من فورمه بيغلب العام. الضريبة لسه بتتعيّن لكل متجر من فورمه بس.
/// الداتا: GET/PUT admin/settings (جدول platform_settings، db/015+016) + GET admin/governorates.
///
/// الحالة كلها فى SettingsCubit؛ الشاشة بتحتفظ بالـTextEditingController بس
/// (النصوص اللى الأدمن بيكتبها) وبترسم الحالة.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => SettingsCubit(),
        child: const _SettingsView(),
      );
}

/// controllers صف واحد من صفوف المحافظات.
class _RowCtrls {
  final pct = TextEditingController();
  final fixed = TextEditingController();
  void dispose() {
    pct.dispose();
    fixed.dispose();
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();
  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  final _custPct = TextEditingController();
  final _custFixed = TextEditingController();
  final _gwPct = TextEditingController();
  final _gwFixed = TextEditingController();
  final _offerSecs = TextEditingController();
  final _locSecs = TextEditingController();
  final _support = TextEditingController();
  final _taxPct = TextEditingController();
  final _accept = TextEditingController();
  final _grace = TextEditingController();
  final _debtCap = TextEditingController();

  /// controllers الصفوف، مربوطة بـid الصف فى الحالة (مش بالترتيب) عشان
  /// حذف صف من النص ما يلبّسش نص صف على صف تانى.
  final Map<int, _RowCtrls> _rows = {};
  bool _seeded = false;

  @override
  void dispose() {
    _custPct.dispose();
    _custFixed.dispose();
    _gwPct.dispose();
    _gwFixed.dispose();
    _offerSecs.dispose();
    _locSecs.dispose();
    _support.dispose();
    _taxPct.dispose();
    _accept.dispose();
    _grace.dispose();
    _debtCap.dispose();
    for (final r in _rows.values) {
      r.dispose();
    }
    super.dispose();
  }

  /// تملّى الـcontrollers مرة واحدة من القيم اللى جايّة من السيرفر.
  void _seed(SettingsState s) {
    if (_seeded || s.vals == null) return;
    _seeded = true;
    final vals = s.vals!;
    // مفيش رقم افتراضى مكتوب فى الكود: القيمة من platform_settings بس.
    // لو المفتاح مش موجود الحقل بيفضل فاضى، والفاضى مش بيتحفظ.
    _custPct.text = vals['fees.customer_pct'] ?? '';
    _custFixed.text = vals['fees.customer_fixed'] ?? '';
    _gwPct.text = vals['fees.gateway_pct'] ?? '';
    _gwFixed.text = vals['fees.gateway_fixed'] ?? '';
    _offerSecs.text = vals['courier.offer_seconds'] ?? '';
    _locSecs.text = vals['courier.location_seconds'] ?? '';
    _taxPct.text = vals['tax.default_pct'] ?? '';
    _accept.text = vals['order_accept_minutes'] ?? '';
    _grace.text = vals['subscription_grace_days'] ?? '';
    _debtCap.text = vals['merchant_debt_cap'] ?? '';
    // القيمة بتتخزن نص في platform_settings؛ لو اتكتبت مرة كـ JSON string بترجع بين علامات تنصيص،
    // والتحقق بيرفضها فيبقى الحفظ كله فاشل. بنشيل كل حاجة غير الأرقام وقت التحميل.
    _support.text = (vals['support_whatsapp'] ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  }

  /// بيزامن controllers الصفوف مع الحالة: ينشئ الجديد ويشيل اللى اتحذف.
  void _syncRows(SettingsState s) {
    final ids = {for (final d in s.rows) d.id};
    for (final id in _rows.keys.where((k) => !ids.contains(k)).toList()) {
      _rows.remove(id)!.dispose();
    }
    for (final d in s.rows) {
      _rows.putIfAbsent(
          d.id,
          () => _RowCtrls()
            ..pct.text = d.pct
            ..fixed.text = d.fixed);
    }
  }

  SettingsInputs _inputs(SettingsState s) => SettingsInputs(
        custPct: _custPct.text,
        custFixed: _custFixed.text,
        gwPct: _gwPct.text,
        gwFixed: _gwFixed.text,
        offerSecs: _offerSecs.text,
        locSecs: _locSecs.text,
        support: _support.text,
        taxPct: _taxPct.text,
        acceptMinutes: _accept.text,
        graceDays: _grace.text,
        debtCap: _debtCap.text,
        rows: [
          for (final d in s.rows)
            (govId: d.govId, pct: _rows[d.id]!.pct.text, fixed: _rows[d.id]!.fixed.text)
        ],
      );

  Future<void> _save(BuildContext context, SettingsState s) async {
    final c = context.read<SettingsCubit>();
    if (s.busy) return;
    final inputs = _inputs(s);
    final err = c.validate(inputs);
    if (err != null) {
      toast(context, err, error: true);
      return;
    }
    try {
      final rejected = await c.save(inputs);
      if (!context.mounted) return;
      // نعيد التهيئة من القيم اللى السيرفر رجّعها بعد الحفظ: الشاشة بتعرض
      // الحقيقة مش اللى اتكتب فى الحقل.
      setState(() => _seeded = false);
      if (rejected.isEmpty) {
        toast(context, kSettingsSaved);
      } else {
        toast(context, '$kSettingsKeysRejected${rejected.join('، ')}', error: true);
      }
    } catch (e) {
      if (!context.mounted) return;
      toast(context, errText(e), error: true);
    }
  }

  Widget _card(String title, String help, List<Widget> fields) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppText.sizeLg)),
              infoTip(help),
            ]),
            const SizedBox(height: AppSpacing.md),
            ...fields,
          ]),
        ),
      );

  Widget _govRow(SettingsState s, int i) {
    final d = s.rows[i];
    final ctl = _rows[d.id]!;
    final taken = s.rows.where((x) => x.id != d.id && x.govId != null).map((x) => x.govId).toSet();
    final items = s.govs.where((g) => g['id'] == d.govId || !taken.contains(g['id'])).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(children: [
        Expanded(
          flex: 4,
          child: DropdownButtonFormField<int>(
            initialValue: d.govId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: kGovernorate),
            items: [
              for (final g in items)
                DropdownMenuItem<int>(value: g['id'] as int, child: Text('${g['name_ar']}')),
            ],
            onChanged: (v) => context.read<SettingsCubit>().setRowGov(d.id, v),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(flex: 3, child: numField(ctl.pct, kPercentLabelFull)),
        const SizedBox(width: AppSpacing.md),
        Expanded(flex: 3, child: numField(ctl.fixed, kFixedEgp)),
        IconButton(
          onPressed: () => context.read<SettingsCubit>().removeRow(d.id),
          icon: const Icon(Icons.delete_outline, color: kDanger),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, s) {
        _seed(s);
        _syncRows(s);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PageHeader(kNavCustomerFees, actions: [
            IconButton(onPressed: c.load, icon: const Icon(Icons.refresh)),
          ]),
          Expanded(
            child: Loader<dynamic>(
              future: s.future,
              onRetry: c.load,
              builder: (j) {
                return ListView(padding: pagePad(context, top: 16), children: [
                  _card(
                    kSettingsCustomerFeeDefault,
                    kSettingsCustomerFeeTip,
                    [
                      Row(children: [
                        Expanded(child: numField(_custPct, kPercentLabelFull)),
                        const SizedBox(width: AppSpacing.md),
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
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: numField(_gwFixed, kFixedAmountEgp)),
                      ]),
                    ],
                  ),
                  _card(
                    kSettingsTaxTitle,
                    kSettingsTaxTip,
                    [numField(_taxPct, kSettingsTaxLabel)],
                  ),
                  _card(
                    kSettingsPerGovernorateFees,
                    kSettingsPerGovernorateTip,
                    [
                      for (var i = 0; i < s.rows.length; i++) _govRow(s, i),
                      TextButton.icon(
                        onPressed: c.addRow,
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
                    kSettingsAcceptTitle,
                    kSettingsAcceptTip,
                    [numField(_accept, kSettingsAcceptLabel)],
                  ),
                  _card(
                    kSettingsSubsTitle,
                    kSettingsSubsTip,
                    [
                      Row(children: [
                        Expanded(child: numField(_grace, kSettingsGraceLabel)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: numField(_debtCap, kSettingsDebtCapLabel)),
                      ]),
                    ],
                  ),
                  _card(
                    kSettingsCourierSupportPhone,
                    kSettingsSupportPhoneTip,
                    [
                      TextField(
                          controller: _support,
                          keyboardType: TextInputType.phone,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: kSettingsSupportPhoneHint)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(kSettingsEmptyNotSaved, style: const TextStyle(fontSize: AppText.sizeSm)),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: s.busy ? null : () => _save(context, s),
                    icon: const Icon(Icons.save_outlined),
                    label: Text(s.busy ? kSaving : kSettingsSave),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ]);
              },
            ),
          ),
        ]);
      },
    );
  }
}
