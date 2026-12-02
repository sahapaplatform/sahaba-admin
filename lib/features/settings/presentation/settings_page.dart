import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// شاشة "الرسوم والضرائب" (الإعدادات): كل نسب ومبالغ الرسوم والضريبة قابلة للتعديل من هنا.
/// الافتراضي العام لكل المنصة، وأي متجر ممكن يتجاوز رسوم البوابة والضريبة من فورمه (قسم التوصيل والفلوس).
/// الداتا: GET/PUT admin/settings (جدول platform_settings، db/015).
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  Future<dynamic>? _f;
  bool _busy = false;
  final _custPct = TextEditingController();
  final _custFixed = TextEditingController();
  final _gwPct = TextEditingController();
  final _gwFixed = TextEditingController();
  final _taxPct = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_custPct, _custFixed, _gwPct, _gwFixed, _taxPct]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load() => setState(() => _f = Api.i.get('settings'));

  static String _v(Map<String, TextEditingController> m, String k) => m[k]!.text.trim();

  Future<void> _save(Map<String, TextEditingController> m) async {
    if (_busy) return;
    for (final e in m.entries) {
      final t = e.value.text.trim();
      if (t.isEmpty || num.tryParse(t) == null || num.parse(t) < 0) {
        toast(context, 'راجع الأرقام: لازم تكون قيم صحيحة 0 أو أكتر', error: true);
        return;
      }
    }
    setState(() => _busy = true);
    try {
      await Api.i.put('settings', {for (final e in m.entries) e.key: e.value.text.trim()});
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
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
            const SizedBox(height: 4),
            Text(help, style: const TextStyle(fontSize: 12.5, height: 1.6, color: Colors.black54)),
            const SizedBox(height: 12),
            ...fields,
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('الرسوم والضرائب', actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final rows = (j['settings'] as List).cast<Map>();
            final vals = {for (final r in rows) '${r['key']}': '${r['value']}'};
            void fill(TextEditingController c, String k) {
              if (c.text.isEmpty) c.text = (vals[k] ?? '0').replaceAll(RegExp(r'\.0+\$'), '');
            }

            final m = <String, TextEditingController>{
              'fees.customer_pct': _custPct,
              'fees.customer_fixed': _custFixed,
              'fees.gateway_pct': _gwPct,
              'fees.gateway_fixed': _gwFixed,
              'tax.default_pct': _taxPct,
            };
            m.forEach((k, c) => fill(c, k));
            return ListView(padding: pagePad(context, top: 16), children: [
              _card(
                'رسوم الخدمة على العميل',
                'بتتضاف للعميل في الـ checkout على كل طلب (أي طريقة دفع). دي دخل سحابة المباشر وملهاش أي علاقة بكشف حساب المتجر.',
                [
                  Row(children: [
                    Expanded(child: numField(_custPct, 'النسبة %')),
                    const SizedBox(width: 12),
                    Expanded(child: numField(_custFixed, 'مبلغ ثابت (ج.م)')),
                  ]),
                ],
              ),
              _card(
                'رسوم بوابة الدفع على المتجر (فيزا/محفظة)',
                'بتتسجل على المتجر عند تسليم الطلب الإلكتروني وبتتجمع في كشف حسابه الشهري (وبتتخصم من مستحق الشريك). بتتحسب من فلوس الأكل بعد الخصم، نفس أساس العمولة. 0 + 0 = مفيش رسوم. ممكن تتجاوزها لمتجر معين من فورم المتجر.',
                [
                  Row(children: [
                    Expanded(child: numField(_gwPct, 'النسبة %')),
                    const SizedBox(width: 12),
                    Expanded(child: numField(_gwFixed, 'مبلغ ثابت (ج.م)')),
                  ]),
                ],
              ),
              _card(
                'الضريبة',
                'النسبة الافتراضية للمتاجر اللي عليها ضريبة. العميل بيدفعها مع الطلب وبتروح للمتجر (للشريك بتتضاف للمستحق له). 0 = مفيش ضريبة. عيّنها لمتجر معين من فورم المتجر.',
                [numField(_taxPct, 'النسبة الافتراضية %')],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _busy ? null : () => _save(m),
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
