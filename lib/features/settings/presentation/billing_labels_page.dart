import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';

/// شاشة "أسماء بنود الحسابات": الأسماء اللي بتظهر في كارت "الحسابات" داخل تطبيق المطعم، اسم واحد لكل نوع حركة.
/// الفاضي = الاسم الافتراضي. نسبة العمولة بتتضاف أوتوماتيك جنب اسم العمولة (مش جزء من الاسم).
/// الداتا: GET/PUT admin/settings، المفتاح `billing.labels` (JSON {kind: label}) في platform_settings.
/// بند جديد مستقبلاً = سطر جديد في [_kinds] + الافتراضي في تطبيق المطعم + النوع في قايمة الباك اند المسموحة.
class BillingLabelsPage extends StatefulWidget {
  const BillingLabelsPage({super.key});
  @override
  State<BillingLabelsPage> createState() => _BillingLabelsPageState();
}

class _BillingLabelsPageState extends State<BillingLabelsPage> {
  // (kind, الاسم الافتراضي في التطبيق, شرح قصير)
  static const _kinds = <(String, String, String)>[
    ('commission', 'عمولة', 'نسبة سحابة من كل طلب. النسبة بتظهر جنب الاسم لوحدها (مثلاً: عمولة 5%).'),
    ('fixed_fee', 'رسم ثابت على كل طلب', 'مبلغ ثابت على كل طلب في خطة نسبة + مبلغ ثابت.'),
    ('over_cap_fee', 'رسوم تجاوز سقف الطلبات', 'رسم الطلبات اللي فوق سقف الشهر في الخطة.'),
    ('subscription_fee', 'اشتراك', 'رسوم الاشتراك الشهري أو السنوي.'),
    ('min_topup', 'تكملة الحد الأدنى الشهري', 'بتتسجل آخر الشهر لو العمولة أقل من الحد الأدنى.'),
    ('payment_fee', 'رسوم الدفع الإلكتروني', 'رسوم البوابة على الطلبات المدفوعة بفيزا أو محفظة.'),
    ('food_credit', 'أكل مدفوع أونلاين لسحابة', 'فلوس الأكل اللي سحابة قبضتها من العميل وهتحوّلها للمتجر.'),
    ('platform_discount', 'خصم ممول من سحابة', 'خصم سحابة اللي بيرجع للمتجر كامل.'),
    ('adjustment', 'تعديلات', 'التعديلات اليدوية من الأدمن.'),
    ('settlement', 'تسويات', 'الفلوس اللي اتسلمت أو اتدفعت لتصفية الحساب.'),
  ];

  Future<dynamic>? _f;
  final Map<String, TextEditingController> _c = {for (final k in _kinds) k.$1: TextEditingController()};
  bool _filled = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _load() => setState(() {
        _filled = false;
        _f = Api.i.get('settings');
      });

  Future<void> _save() async {
    if (_busy) return;
    final m = {
      for (final k in _kinds)
        if (_c[k.$1]!.text.trim().isNotEmpty) k.$1: _c[k.$1]!.text.trim(),
    };
    if (m.values.any((v) => v.length > 60)) {
      toast(context, 'الاسم لازم يبقى 60 حرف أو أقل', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await Api.i.put('settings', {'billing.labels': jsonEncode(m)});
      if (mounted) toast(context, 'اتحفظت الأسماء');
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('أسماء بنود الحسابات', actions: [
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
      ]),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            if (!_filled) {
              _filled = true;
              final rows = (j['settings'] as List).cast<Map>();
              final raw = rows.where((r) => r['key'] == 'billing.labels').map((r) => '${r['value']}').firstOrNull;
              Map saved = {};
              try {
                if (raw != null) saved = jsonDecode(raw) as Map;
              } catch (_) {}
              for (final k in _kinds) {
                _c[k.$1]!.text = '${saved[k.$1] ?? ''}';
              }
            }
            return ListView(padding: pagePad(context, top: 16), children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Text('الأسماء في كارت الحسابات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      infoTip('الأسماء دي بتظهر للمتجر في تطبيق المطعم (الإعدادات > الحسابات). سيب الخانة فاضية عشان الاسم الافتراضي. كل متجر بيشوف بس البنود اللي عنده حركات.'),
                    ]),
                    const SizedBox(height: 12),
                    for (final k in _kinds)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: TextField(
                          controller: _c[k.$1],
                          maxLength: 60,
                          decoration: InputDecoration(
                            labelText: 'الافتراضي: ${k.$2}',
                            helperText: k.$3,
                            counterText: '',
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.save_outlined),
                label: Text(_busy ? 'بيحفظ...' : 'حفظ الأسماء'),
              ),
              const SizedBox(height: 24),
            ]);
          },
        ),
      ),
    ]);
  }
}
