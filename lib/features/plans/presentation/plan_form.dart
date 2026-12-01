import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import 'billing_labels.dart';

/// Create / edit one plan. Every number is typed here; nothing is fixed in code.
class PlanForm extends StatefulWidget {
  final Map<String, dynamic>? plan;
  const PlanForm(this.plan, {super.key});
  @override
  State<PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<PlanForm> {
  late final Map<String, dynamic> p = widget.plan ?? {};
  late String _type = p['billing_type'] as String? ?? 'flat_monthly';
  late String _capMode = p['over_cap_behavior'] as String? ?? 'block';
  late bool _active = p['is_active'] != false;
  late bool _auto = p['auto_renew'] == true;
  late bool _online = p['allow_online_payment'] != false;
  bool _busy = false;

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

  bool get _hasFlat => _type == 'flat_monthly' || _type == 'flat_plus_percent';
  bool get _hasPct => _type != 'flat_monthly';

  num? _n(TextEditingController c) => c.text.trim().isEmpty ? null : num.tryParse(c.text.trim());

  Widget _field(TextEditingController c, String label, String help, {bool number = true, TextInputType? kt}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        TextField(
          controller: c,
          keyboardType: kt ?? (number ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text),
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
        ),
        HelpText(help),
      ]);

  String? _validate() {
    if (_name.text.trim().isEmpty) return 'اسم الباقة مطلوب';
    for (final c in [_price, _pct, _fixed, _min, _capFee, _annual, _grace, _prio, _sort, _term, _cap, _items]) {
      if (c.text.trim().isNotEmpty && num.tryParse(c.text.trim()) == null) return 'فيه خانة رقمية مكتوب فيها حاجة مش رقم';
    }
    if ((_n(_pct) ?? 0) > 100 || (_n(_annual) ?? 0) > 100) return 'النسبة لازم تكون بين 0 و 100';
    for (final c in [_price, _pct, _fixed, _min, _capFee, _annual, _grace]) {
      if ((_n(c) ?? 0) < 0) return 'مفيش أرقام بالسالب';
    }
    if (_cap.text.trim().isNotEmpty && (_n(_cap) ?? 0) < 1) return 'سقف الطلبات لازم يكون 1 أو أكتر (أو سيبه فاضي)';
    if (_items.text.trim().isNotEmpty && (_n(_items) ?? 0) < 1) return 'أقصى عدد منتجات لازم يكون 1 أو أكتر (أو سيبه فاضي)';
    final term = _n(_term) ?? 1;
    if (term < 1 || term > 60) return 'مدة الاشتراك الافتراضية من 1 إلى 60 شهر';
    if ((_n(_grace) ?? 0) > 60) return 'أيام السماح لحد 60 يوم';
    for (final c in [_bColor, _bText]) {
      final t = c.text.trim();
      if (t.isNotEmpty && !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(t)) return 'اللون لازم يكون كود زي #0F6944';
    }
    return null;
  }

  Map<String, dynamic> _body() {
    String? s(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    return {
      'name': _name.text.trim(),
      'name_en': s(_nameEn),
      'description': s(_desc),
      'is_active': _active,
      'sort_order': (_n(_sort) ?? 0).toInt(),
      'billing_type': _type,
      'monthly_price': _hasFlat ? (_n(_price) ?? 0) : 0,
      'commission_percent': _hasPct ? (_n(_pct) ?? 0) : 0,
      'fixed_fee_per_order': _type == 'percent_plus_fixed' ? (_n(_fixed) ?? 0) : 0,
      'min_monthly_fee': _n(_min) ?? 0,
      'monthly_order_cap': _n(_cap)?.toInt(),
      'over_cap_behavior': _capMode,
      'over_cap_fee': _capMode == 'per_order_fee' ? (_n(_capFee) ?? 0) : 0,
      'annual_discount_percent': _hasFlat ? (_n(_annual) ?? 0) : 0,
      'default_term_months': (_n(_term) ?? 1).toInt(),
      'grace_days': (_n(_grace) ?? 0).toInt(),
      'auto_renew': _auto,
      'badge_text_ar': s(_bAr),
      'badge_text_en': s(_bEn),
      'badge_color': s(_bColor),
      'badge_text_color': s(_bText),
      'home_priority': (_n(_prio) ?? 0).toInt(),
      'max_items': _n(_items)?.toInt(),
      'allow_online_payment': _online,
    };
  }

  Future<void> _save() async {
    final err = _validate();
    if (err != null) {
      toast(context, err, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      if (widget.plan == null) {
        await Api.i.create('plans', _body());
      } else {
        await Api.i.update('plans', p['id'] as String, _body());
      }
      Api.i.clearCache();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.plan == null ? 'باقة جديدة' : 'تعديل الباقة'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const HelpText('الباقة هي اتفاق بيتسجل على المتجر: بيدفع كام، وبيتحاسب إزاي، وبياخد إيه. كل الأرقام من عندك وتقدر تعدلها في أي وقت (التعديل بيسري على الاشتراكات الجديدة والتجديد، والاشتراكات الشغالة بتفضل بشروطها اللي اتفقتوا عليها).'),
            const SectionTitle('بيانات الباقة', 'الاسم اللي هتشوفه إنت في الأدمن.'),
            _field(_name, 'اسم الباقة (عربي) *', 'مثال: الباقة الأساسية. بيظهر في قائمة الخطط وعند تعيين الاشتراك.', number: false),
            _field(_nameEn, 'اسم الباقة (إنجليزي)', 'اختياري. للاستخدام لو احتجنا نعرض الاسم بالإنجليزي.', number: false),
            _field(_desc, 'وصف', 'اختياري. ملاحظة داخلية تفكرك الباقة دي لمين.', number: false),
            _field(_sort, 'الترتيب في القائمة', 'رقم صغير يظهر أول. سيبه فاضي لو مش فارق.'),
            SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('مفعّلة'),
                subtitle: const Text('لو قفلتها مش هتظهر عند تعيين اشتراك جديد، لكن المتاجر المشتركة فيها فعلا بتكمل عادي.',
                    style: TextStyle(fontSize: 12)),
                value: _active,
                onChanged: (v) => setState(() => _active = v)),
            const SectionTitle('طريقة الحساب', 'ده أهم اختيار: المتجر هيتحاسب إزاي.'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'نوع الباقة', border: OutlineInputBorder()),
              items: [for (final e in kBillingTypes.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => setState(() => _type = v ?? 'flat_monthly'),
            ),
            HelpText(kBillingTypeHelp[_type] ?? ''),
            if (_hasFlat)
              _field(_price, 'السعر الشهري (ج.م)', 'بيتحسب على المدة كلها وقت بدء الاشتراك أو تجديده. سيبه 0 لو الباقة من غير اشتراك مدفوع (زي الباقة الأساسية).'),
            if (_hasPct)
              _field(_pct, 'النسبة من سعر الأكل (%)', 'بتتحسب على كل طلب يتسلّم فقط. مثال: 5 يعني 5%. الطلب الملغي مفيش عليه حاجة.'),
            if (_type == 'percent_plus_fixed')
              _field(_fixed, 'مبلغ ثابت على كل طلب (ج.م)', 'بيتضاف على كل طلب يتسلّم فوق النسبة.'),
            _field(_min, 'حد أدنى شهري (ج.م)', 'اختياري. لو إجمالي النسب والرسوم في الشهر أقل منه، الفرق بيتضاف لحساب المتجر في آخر الشهر (بيتحسب بالتناسب لو الاشتراك بدأ أو اتغير في نص الشهر). سيبه 0 لو مش عايزه.'),
            const SectionTitle('سقف الطلبات الشهري (اختياري)', 'تحدد أقصى عدد طلبات في الشهر للباقة دي. سيب الخانة فاضية لو مفيش سقف.'),
            _field(_cap, 'أقصى عدد طلبات في الشهر', 'بيتعد كل الطلبات غير الملغية من أول الشهر (أو من بداية الاشتراك لو بدأ في نص الشهر).'),
            if (_cap.text.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _capMode,
                decoration: const InputDecoration(labelText: 'لما السقف يخلص', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'block', child: Text('المتجر يقفل للطلبات الجديدة')),
                  DropdownMenuItem(value: 'per_order_fee', child: Text('يكمل ويدفع رسم على كل طلب زيادة')),
                ],
                onChanged: (v) => setState(() => _capMode = v ?? 'block'),
              ),
              HelpText(_capMode == 'block'
                  ? 'المتجر مش بيستقبل طلبات جديدة لحد الشهر الجديد، والعملاء يشوفوه مقفول. الطلب الملغي بيفضي مكان.'
                  : 'المتجر بيكمل شغل عادي، وكل طلب بعد السقف بيتسجل عليه الرسم اللي تحدده تحت لما يتسلّم.'),
              if (_capMode == 'per_order_fee') _field(_capFee, 'الرسم على كل طلب فوق السقف (ج.م)', 'بيتسجل على الطلب لما يتسلّم.'),
            ],
            const SectionTitle('المدة والتجديد', 'بتتحدد وقت تعيين الاشتراك، والأرقام هنا هي الافتراضي.'),
            _field(_term, 'مدة الاشتراك الافتراضية (بالشهور)', 'بتظهر مختارة تلقائيا لما تعين الباقة لمتجر. تقدر تغيرها وقتها.'),
            if (_hasFlat)
              _field(_annual, 'خصم الاشتراك السنوي (%)', 'بينطبق لما المدة 12 شهر أو أكتر. مثال: 10 يعني السنة بسعر 10.8 شهر. سيبه 0 لو مفيش خصم.'),
            _field(_grace, 'أيام سماح بعد النهاية', 'عدد الأيام اللي المتجر يفضل فيها شغال بعد انتهاء الاشتراك قبل ما يتقفل. الافتراضي 0 يعني يتقفل فورا.'),
            SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تجديد تلقائي'),
                subtitle: const Text('لو شغّال، الاشتراك بيتجدد لوحده بنفس الشروط لما ينتهي، ورسومه بتتسجل في كشف الحساب.',
                    style: TextStyle(fontSize: 12)),
                value: _auto,
                onChanged: (v) => setState(() => _auto = v)),
            const SectionTitle('مميزات الباقة', 'اللي المتجر بياخده من الباقة دي. كلها اختيارية. بتسري على المتاجر المشتركة فورا.'),
            _field(_bAr, 'شارة الباقة (عربي)', 'نص يظهر على كارت المتجر في موقع العميل، جنب الشارة العادية. فاضي = مفيش شارة. مثال: مميز.', number: false),
            _field(_bEn, 'شارة الباقة (إنجليزي)', 'نفس الشارة للعميل اللي بيستخدم الإنجليزي.', number: false),
            _field(_bColor, 'لون خلفية الشارة', 'كود لون زي #0F6944. فاضي = لون الموقع الافتراضي.', number: false),
            _field(_bText, 'لون نص الشارة', 'كود لون زي #FFFFFF. فاضي = أبيض.', number: false),
            _field(_prio, 'أولوية الظهور في الرئيسية', 'رقم أكبر = المتجر يظهر أعلى في القايمة (قبل الأقرب). 0 = ترتيب عادي حسب المسافة.'),
            _field(_items, 'أقصى عدد منتجات', 'فاضي = من غير حد. لو المتجر وصل للحد مش هيقدر يضيف منتج جديد.'),
            SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('الدفع أونلاين (فيزا ومحفظة)'),
                subtitle: const Text('لو قفلته، المتجر بياخد كاش بس مهما كانت إعدادات الدفع بتاعته.', style: TextStyle(fontSize: 12)),
                value: _online,
                onChanged: (v) => setState(() => _online = v)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('حفظ')),
      ],
    );
  }
}
