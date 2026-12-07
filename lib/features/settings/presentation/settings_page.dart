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

class _SettingsView extends StatefulWidget {
  const _SettingsView();
  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  final _gwPct = TextEditingController();
  final _gwFixed = TextEditingController();
  final _offerSecs = TextEditingController();
  final _locSecs = TextEditingController();
  final _support = TextEditingController();

  bool _seeded = false;

  @override
  void dispose() {
    _gwPct.dispose();
    _gwFixed.dispose();
    _offerSecs.dispose();
    _locSecs.dispose();
    _support.dispose();
    super.dispose();
  }

  /// تملّى الـcontrollers مرة واحدة من القيم اللى جايّة من السيرفر.
  void _seed(SettingsState s) {
    if (_seeded || s.vals == null) return;
    _seeded = true;
    final vals = s.vals!;
    _gwPct.text = vals['fees.gateway_pct'] ?? '2.75';
    _gwFixed.text = vals['fees.gateway_fixed'] ?? '3';
    _offerSecs.text = vals['courier.offer_seconds'] ?? '180';
    _locSecs.text = vals['courier.location_seconds'] ?? '45';
    // القيمة بتتخزن نص في platform_settings؛ لو اتكتبت مرة كـ JSON string بترجع بين علامات تنصيص،
    // والتحقق بيرفضها فيبقى الحفظ كله فاشل. بنشيل كل حاجة غير الأرقام وقت التحميل.
    _support.text = (vals['support_whatsapp'] ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  }

  SettingsInputs _inputs(SettingsState s) => SettingsInputs(
        gwPct: _gwPct.text,
        gwFixed: _gwFixed.text,
        offerSecs: _offerSecs.text,
        locSecs: _locSecs.text,
        support: _support.text,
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
      await c.save(inputs);
      if (!context.mounted) return;
      toast(context, kSettingsSaved);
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

  @override
  Widget build(BuildContext context) {
    final c = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, s) {
        _seed(s);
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
                    [
                      TextField(
                          controller: _support,
                          keyboardType: TextInputType.phone,
                          textDirection: TextDirection.ltr,
                          decoration: const InputDecoration(labelText: kSettingsSupportPhoneHint)),
                    ],
                  ),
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
