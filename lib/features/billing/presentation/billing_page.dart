import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';

/// Accounts screen: what each restaurant owes, with a statement per restaurant.
class BillingPage extends StatefulWidget {
  const BillingPage({super.key});
  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  Future<List<Map<String, dynamic>>>? _f;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = _fetch());

  Future<List<Map<String, dynamic>>> _fetch() async {
    Api.i.clearCache();
    final j = await Api.i.get('billing') as Map;
    return (j['restaurants'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> _open(Map<String, dynamic> r) async {
    await showDialog<void>(context: context, builder: (_) => _Statement(r));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('الحسابات والمستحقات', actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: HelpText('كل متجر عليه رصيد: المبلغ اللي المتجر مدينه لك. بيزيد مع نسبة كل طلب يتسلّم ورسوم الاشتراك، وبينقص لما تسجل تسوية (فلوس استلمتها). المتاجر مترتبة بالأكتر مستحقات. اضغط على متجر لتشوف كشف حسابه بالتفصيل.'),
      ),
      Expanded(
        child: Loader<List<Map<String, dynamic>>>(
          future: _f,
          onRetry: _load,
          builder: (rs) => rs.isEmpty
              ? emptyPage('مفيش متاجر')
              : ListView(padding: pagePad(context, top: 8), children: [
                  for (final r in rs)
                    Card(
                      child: ResTile(
                        onTap: () => _open(r),
                        leading: const Icon(Icons.receipt_long_outlined, color: kBrand),
                        title: Text('${r['name']}${r['branch_name'] != null ? ' - ${r['branch_name']}' : ''}'),
                        subtitle: Text('${r['plan_name'] ?? 'من غير اشتراك'} • ${kBillingTypes[r['billing_type']] ?? ''} • الشهر ده: ${money(r['month_total'])}'),
                        actions: [
                          Text(money(r['balance']),
                              style: TextStyle(fontWeight: FontWeight.bold, color: numOf(r['balance']) > 0 ? Colors.red.shade700 : Colors.black54)),
                          const Icon(Icons.chevron_left),
                        ],
                      ),
                    ),
                ]),
        ),
      ),
    ]);
  }
}

class _Statement extends StatefulWidget {
  final Map<String, dynamic> r;
  const _Statement(this.r);
  @override
  State<_Statement> createState() => _StatementState();
}

class _StatementState extends State<_Statement> {
  Future<Map<String, dynamic>>? _f;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() {
        Api.i.clearCache();
        _f = Api.i.get('billing', query: {'restaurant_id': '${widget.r['restaurant_id']}'}).then((v) => v as Map<String, dynamic>);
      });

  Future<void> _entry(bool settle, num balance) async {
    final amount = TextEditingController(text: settle && balance > 0 ? '${balance.toStringAsFixed(2)}' : '');
    final note = TextEditingController();
    final ok = await showDialogChecked(
      () {
        final a = num.tryParse(amount.text.trim());
        if (a == null || a == 0) return 'اكتب مبلغ صحيح';
        if (settle && a < 0) return 'مبلغ التسوية لازم يكون موجب';
        if (!settle && note.text.trim().isEmpty) return 'السبب مطلوب في التعديل اليدوي';
        return null;
      },
      context: context,
      builder: (c) => AlertDialog(
        title: Text(settle ? 'تسجيل تسوية (استلام فلوس)' : 'تعديل يدوي على الحساب'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              HelpText(settle
                  ? 'سجل الفلوس اللي استلمتها من المتجر. المبلغ بيتخصم من المستحق، ومينفعش يكون أكبر منه.'
                  : 'لتصحيح أي حاجة يدويا، زي رد فلوس طلب اتلغى بعد التسليم. اكتب مبلغ موجب لو هتزود على المتجر، وسالب (-) لو هتنقص من حسابه.'),
              TextField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(labelText: settle ? 'المبلغ المستلم (ج.م)' : 'المبلغ (ج.م) موجب أو سالب', border: const OutlineInputBorder())),
              HelpText(settle ? 'الافتراضي هو كل المستحق. غيره لو استلمت جزء.' : 'مثال: -50 يخصم 50 جنيه من المستحق.'),
              const SizedBox(height: 8),
              TextField(controller: note, decoration: InputDecoration(labelText: settle ? 'ملاحظة (اختياري)' : 'السبب (مطلوب)', border: const OutlineInputBorder())),
              HelpText(settle ? 'مثال: كاش، أو تحويل فودافون كاش يوم كذا.' : 'بيتسجل في الكشف عشان تفتكر ليه اتعدل.'),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('تسجيل')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.i.post(settle ? 'billing/settle' : 'billing/adjust', {
        'restaurant_id': widget.r['restaurant_id'],
        'amount': num.parse(amount.text.trim()),
        'note': note.text.trim(),
      });
      if (mounted) toast(context, 'اتسجل');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('كشف حساب ${widget.r['name']}'),
      content: SizedBox(
        width: 560,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _f,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
            if (s.hasError) return Text(errText(s.error!));
            final d = s.data!;
            final sub = d['subscription'] as Map<String, dynamic>?;
            final totals = (d['month_totals'] as Map).cast<String, dynamic>();
            final entries = (d['entries'] as List).cast<Map<String, dynamic>>();
            return SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  numOf(d['balance']) < 0 ? 'المستحق للمتجر عند سحابة: ${money(-numOf(d['balance']))}' : 'المستحق على المتجر: ${money(d['balance'])}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: numOf(d['balance']) < 0 ? kBrand : null)),
                HelpText(numOf(d['balance']) < 0
                    ? 'سحابة بتدفع للمتجر: فلوس الأكل اللي قبضتها من العملاء ناقص العمولة والرسوم. لو 0 يبقى الحساب متصفي.'
                    : 'إجمالي كل اللي اتسجل على المتجر ناقص التسويات. لو 0 يبقى الحساب متصفي.'),
                Wrap(spacing: 8, children: [
                  FilledButton.icon(onPressed: () => _entry(true, numOf(d['balance'])), icon: const Icon(Icons.payments_outlined), label: const Text('تسجيل تسوية')),
                  OutlinedButton.icon(onPressed: () => _entry(false, 0), icon: const Icon(Icons.tune), label: const Text('تعديل يدوي')),
                ]),
                const SectionTitle('الاشتراك الحالي', 'الشروط المتفق عليها مع المتجر وقت بدء الاشتراك.'),
                if (sub == null)
                  const Text('مفيش اشتراك')
                else ...[
                  Text('${sub['plan_name']} • ${kBillingTypes[sub['billing_type']] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(planTerms({...sub, 'monthly_price_snapshot': sub['monthly_price']}), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text('من ${dOnly(sub['starts_at'])} إلى ${dOnly(sub['ends_at'])}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  if (sub['monthly_order_cap'] != null)
                    Text('الطلبات المستخدمة من السقف: ${sub['orders_used']} / ${sub['monthly_order_cap']}', style: const TextStyle(fontSize: 12)),
                ],
                SectionTitle('الشهر ده (${'${d['month']}'.substring(0, 7)})', 'طلبات اتسلّمت: ${d['delivered_orders']} • مبيعات الأكل بعد الخصم: ${money(d['delivered_food_total'])}'),
                if (numOf(d['restaurant_discount_total']) > 0 || numOf(d['platform_discount_total']) > 0)
                  HelpText('خصومات المطعم: ${money(d['restaurant_discount_total'])} (بيتحملها المطعم) • خصومات سحابة: ${money(d['platform_discount_total'])} (بترجع للمطعم كاملة) • أساس العمولة: ${money(d['commission_base_total'])}'),
                if (numOf(d['partner_delivered_orders']) > 0)
                  HelpText('متجر شريك: ${d['partner_delivered_orders']} طلب بتوصيل سحابة • مبيعات الأكل المتجمعة للمتجر: ${money(d['partner_food_total'])} • تتحول له آخر الشهر ناقص العمولة'),
                if (numOf(d['platform_delivered_orders']) > 0)
                  HelpText('توصيل سحابة الشهر ده: ${d['platform_delivered_orders']} طلب • رسوم التوصيل بتاعتها ${money(d['platform_delivery_fee_total'])} لسحابة • فلوس الأكل اتدفعت للمتجر عند الاستلام من المندوب'),
                if (totals.isEmpty) const HelpText('مفيش حاجة اتسجلت الشهر ده لسه.'),
                for (final e in totals.entries)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(kEntryKinds[e.key] ?? e.key),
                    subtitle: Text(kEntryKindHelp[e.key] ?? '', style: const TextStyle(fontSize: 11)),
                    trailing: Text(money(e.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                const SectionTitle('آخر الحركات', 'كل حركة على الحساب من الأحدث للأقدم. الأحمر = مستحق عليه، الأخضر = اتسدد أو اتخصم.'),
                if (entries.isEmpty) const HelpText('مفيش حركات.'),
                for (final e in entries)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${kEntryKinds[e['kind']] ?? e['kind']}${e['order_number'] != null ? ' • طلب #${e['order_number']}' : ''}'),
                    subtitle: Text('${dt(e['created_at'])}${e['note'] != null ? ' • ${e['note']}' : ''}', style: const TextStyle(fontSize: 11)),
                    trailing: e['kind'] == 'delivery_fee'
                        ? Text(money(e['base_amount']), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54))
                        : Text(money(e['amount']), style: TextStyle(fontWeight: FontWeight.bold, color: numOf(e['amount']) >= 0 ? Colors.red.shade700 : kBrand)),
                  ),
              ]),
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))],
    );
  }
}
