import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../state/plan_form_cubit.dart';
import 'billing_labels.dart';

/// Create / edit one plan. Every number is typed here; nothing is fixed in code.
/// الحالة (نوع الفوترة، تجاوز الحد، التفعيل، الحفظ) فى PlanFormCubit،
/// والنصوص اللى بتتكتب فى الـcontrollers جوه الشاشة.
class PlanForm extends StatelessWidget {
  final Map<String, dynamic>? plan;
  const PlanForm(this.plan, {super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => PlanFormCubit(plan),
        child: const _PlanDialog(),
      );
}

class _PlanDialog extends StatefulWidget {
  const _PlanDialog();
  @override
  State<_PlanDialog> createState() => _PlanDialogState();
}

class _PlanDialogState extends State<_PlanDialog> {
  late final PlanFormCubit _cubit;
  late final Map<String, dynamic> p;

  TextEditingController _c(String k, {String zero = ''}) {
    final v = p[k];
    if (v == null) return TextEditingController(text: zero);
    final n = num.tryParse('$v');
    return TextEditingController(text: n == null ? '$v' : (n == n.roundToDouble() ? n.toStringAsFixed(0) : '$n'));
  }

  late final _name = _c('name');
  late final _nameEn = _c('name_en');
  late final _desc = _c('description');
  late final _sort = _c('sort_order');
  late final _price = _c('monthly_price');
  late final _pct = _c('commission_percent');
  late final _fixed = _c('fixed_fee_per_order');
  late final _min = _c('min_monthly_fee');
  late final _cap = _c('monthly_order_cap');
  late final _capFee = _c('over_cap_fee');
  late final _term = _c('default_term_months', zero: '1');
  late final _annual = _c('annual_discount_percent');
  late final _grace = _c('grace_days');
  late final _bAr = _c('badge_text_ar');
  late final _bEn = _c('badge_text_en');
  late final _bColor = _c('badge_color');
  late final _bText = _c('badge_text_color');
  late final _prio = _c('home_priority');
  late final _items = _c('max_items');

  @override
  void initState() {
    super.initState();
    _cubit = context.read<PlanFormCubit>();
    p = _cubit.plan ?? {};
    if (_cap.text.trim().isEmpty != _cubit.state.capEmpty) {
      // الحالة الابتدائية للكيوبت مفترضة إن الخانة فاضية؛ نظبطها على الخطة المفتوحة.
      _cubit.setCapEmpty(_cap.text.trim().isEmpty);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name, _nameEn, _desc, _sort, _price, _pct, _fixed, _min, _cap, _capFee,
      _term, _annual, _grace, _bAr, _bEn, _bColor, _bText, _prio, _items
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  PlanInputs _inputs() => PlanInputs(
        name: _name.text,
        nameEn: _nameEn.text,
        description: _desc.text,
        sort: _sort.text,
        price: _price.text,
        pct: _pct.text,
        fixed: _fixed.text,
        min: _min.text,
        cap: _cap.text,
        capFee: _capFee.text,
        term: _term.text,
        annual: _annual.text,
        grace: _grace.text,
        badgeAr: _bAr.text,
        badgeEn: _bEn.text,
        badgeColor: _bColor.text,
        badgeTextColor: _bText.text,
        priority: _prio.text,
        items: _items.text,
      );

  Future<void> _save() async {
    final inputs = _inputs();
    final err = _cubit.validate(inputs);
    if (err != null) {
      toast(context, err, error: true);
      return;
    }
    try {
      await _cubit.save(inputs);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      toast(context, errText(e), error: true);
    }
  }

  Widget _field(TextEditingController c, String label, String help,
          {bool number = true, TextInputType? kt, ValueChanged<String>? onChanged}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: c,
          keyboardType: kt ?? (number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text),
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          onChanged: onChanged,
        ),
        HelpText(help),
      ]);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlanFormCubit, PlanFormState>(
      builder: (context, st) => AlertDialog(
        title: Text(_cubit.plan == null ? kPlanNew : kPlanEdit),
        content: SizedBox(
          width: AppSizes.dialogLg,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const HelpText(kPlansIntroTip),
              const SectionTitle(kPlanDataSection, kPlanInternalNameTip),
              _field(_name, kPlanNameAr, kPlanNameHint, number: false),
              _field(_nameEn, kPlanNameEn, kPlanNameEnTip, number: false),
              _field(_desc, kDescription, kPlanNoteTip, number: false),
              _field(_sort, kPlanListOrder, kPlanListOrderTip),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(kPlanActive),
                  subtitle: const Text(kPlanActiveToggleTip, style: TextStyle(fontSize: AppText.sizeXs)),
                  value: st.active,
                  onChanged: _cubit.setActive),
              const SectionTitle(kPlanBillingType, kPlanTypeTip),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: st.type,
                decoration: const InputDecoration(labelText: kPlanType, border: OutlineInputBorder()),
                items: [for (final e in kBillingTypes.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                onChanged: (v) => _cubit.setType(v ?? 'flat_monthly'),
              ),
              HelpText(kBillingTypeHelp[st.type] ?? ''),
              if (st.hasFlat) _field(_price, kPlanMonthlyPrice, kPlanSubscriptionFeeTip),
              if (st.hasPct) _field(_pct, kPlanFoodPercent, kPlanCommissionTip),
              if (st.type == 'percent_plus_fixed') _field(_fixed, kPlanFixedPerOrder, kPlanAddedAbovePercent),
              _field(_min, kPlanMinMonthly, kPlanMinMonthlyTip),
              const SectionTitle(kPlanMonthlyCap, kPlanMaxOrdersTip),
              _field(_cap, kPlanMaxOrdersMonth, kPlanOrderCapTip,
                  onChanged: (v) => _cubit.setCapEmpty(v.trim().isEmpty)),
              if (!st.capEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: st.capMode,
                  decoration: const InputDecoration(labelText: kPlanWhenCapReached, border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'block', child: Text(kPlanOverCapBlock)),
                    DropdownMenuItem(value: 'per_order_fee', child: Text(kPlanOverCapPayFee)),
                  ],
                  onChanged: (v) => _cubit.setCapMode(v ?? 'block'),
                ),
                HelpText(st.capMode == 'block' ? kPlanOverCapBlockTip : kPlanOverCapContinueTip),
                if (st.capMode == 'per_order_fee') _field(_capFee, kPlanOverCapFee, kPlanRecordedOnDelivery),
              ],
              const SectionTitle(kPlanDurationSection, kPlanDefaultsTip),
              _field(_term, kPlanDefaultMonths, kPlanDefaultPickTip),
              if (st.hasFlat) _field(_annual, kPlanYearlyDiscount, kPlanYearlyDiscountTip),
              _field(_grace, kPlanGraceDays, kPlanGraceDaysTip),
              const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(kPlanAutoRenewOff, style: TextStyle(fontSize: AppText.sizeXs, color: kInkMuted))),
              const SectionTitle(kPlanFeatures, kPlanFeaturesTip),
              _field(_bAr, kPlanBadgeAr, kPlanBadgeTextTip, number: false),
              _field(_bEn, kPlanBadgeEn, kPlanBadgeEnTip, number: false),
              _field(_bColor, kPlanBadgeBg, kPlanBadgeBgTip, number: false),
              _field(_bText, kBadgeTextColor, kPlanBadgeTextColorTip, number: false),
              _field(_prio, kPlanHomePriority, kPlanHomePriorityTip),
              _field(_items, kPlanMaxProducts, kPlanMaxProductsEmptyTip),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(kOnlinePaymentLabel),
                  subtitle: const Text(kPlanOnlinePaymentOffTip, style: TextStyle(fontSize: AppText.sizeXs)),
                  value: st.online,
                  onChanged: _cubit.setOnline),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: st.busy ? null : () => Navigator.pop(context, false), child: const Text(kAuditActionCancel)),
          FilledButton(onPressed: st.busy ? null : _save, child: const Text(kSave)),
        ],
      ),
    );
  }
}
