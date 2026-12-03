import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import 'courier_labels.dart';
import 'courier_ledger.dart';
import 'courier_location.dart';

/// شاشة "المناديب": تشغيل النظام، إضافة/تعديل/إيقاف مندوب، كود التفعيل، والعهدة والتسوية.
/// الداتا: GET/POST/PATCH admin/couriers، POST admin/couriers/:id/code، POST admin/courier-toggle.
class CouriersPage extends StatefulWidget {
  const CouriersPage({super.key});
  @override
  State<CouriersPage> createState() => _CouriersPageState();
}

class _CouriersPageState extends State<CouriersPage> {
  Future<dynamic>? _f;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = Api.i.get('couriers'));

  Future<void> _guard(Future<void> Function() fn, {String? done}) async {
    try {
      await fn();
      if (done != null && mounted) toast(context, done);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    }
  }

  Future<void> _showCode(String name, String code) async {
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('كود تفعيل $name'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          SelectableText(code, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 4)),
          const SizedBox(height: 10),
          const Text('الكود بيظهر مرة واحدة بس. ابعته للمندوب، هيدخل بيه مع رقم تليفونه. لو ضاع اعمل كود جديد.',
              textAlign: TextAlign.center),
        ]),
        actions: [
          TextButton(onPressed: () => copyText(c, code), child: const Text('نسخ')),
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text('تمام')),
        ],
      ),
    );
  }

  Future<void> _edit([Map<String, dynamic>? k]) async {
    final name = TextEditingController(text: '${k?['name'] ?? ''}');
    final phone = TextEditingController(text: '${k?['phone'] ?? ''}');
    final notes = TextEditingController(text: '${k?['notes'] ?? ''}');
    final email = TextEditingController(text: '${k?['email'] ?? ''}');
    var period = '${k?['settlement_period'] ?? 'daily'}';
    final days = TextEditingController(text: '${k?['settlement_custom_days'] ?? 7}');
    final ok = await showDialogChecked(
      () => name.text.trim().isEmpty || phone.text.replaceAll(RegExp(r'[^0-9]'), '').length < 8 ? 'راجع الاسم ورقم التليفون' : null,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(k == null ? 'مندوب جديد' : 'تعديل المندوب'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
                TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'رقم التليفون (بيدخل بيه)')),
                TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'إيميل المندوب (لإرسال كود الدخول لو نسيه)')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: period,
                  decoration: InputDecoration(label: fieldLabel('فترة التسوية', 'كل قد إيه بتقعد معاه وتصفّي العهدة. بتظهر لك بس عشان تفتكر، التسوية نفسها بتتسجل بإيدك.')),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('يومي')),
                    DropdownMenuItem(value: 'weekly', child: Text('أسبوعي')),
                    DropdownMenuItem(value: 'custom', child: Text('كل عدد أيام')),
                  ],
                  onChanged: (v) => set(() => period = v ?? 'daily'),
                ),
                if (period == 'custom') numField(days, 'كل كام يوم'),
                TextField(controller: notes, decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)')),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final body = {
      'name': name.text.trim(),
      'phone': phone.text.trim(),
      'notes': notes.text.trim(),
      'email': email.text.trim(),
      'settlement_period': period,
      if (period == 'custom') 'settlement_custom_days': int.tryParse(days.text.trim()) ?? 7,
    };
    await _guard(() async {
      if (k == null) {
        final j = await Api.i.post('couriers', body) as Map;
        if (mounted) await _showCode(name.text.trim(), '${j['activation_code']}');
      } else {
        await Api.i.update('couriers', '${k['id']}', body);
      }
    }, done: k == null ? null : 'اتحفظ');
  }

  Future<void> _newCode(Map<String, dynamic> k) async {
    if (!await confirmDialog(context, 'كود جديد لـ ${k['name']}؟ الكود القديم والجلسة الحالية هيتقفلوا ومحتاج يدخل بالكود الجديد.', ok: 'كود جديد')) return;
    await _guard(() async {
      final j = await Api.i.post('couriers/${k['id']}/code', {}) as Map;
      if (mounted) await _showCode('${k['name']}', '${j['activation_code']}');
    });
  }

  Future<void> _toggleActive(Map<String, dynamic> k) async {
    final on = k['is_active'] == true;
    if (on && !await confirmDialog(context, 'إيقاف ${k['name']}؟ مش هيستقبل طلبات جديدة. عهدته وتسويته تفضل زي ما هي.', ok: 'إيقاف')) return;
    await _guard(() => Api.i.update('couriers', '${k['id']}', {'is_active': !on}), done: on ? 'اتوقف' : 'اتفعّل');
  }

  Future<void> _setEnabled(bool v) async {
    if (v && !await confirmDialog(context, 'تشغيل نظام المناديب؟ أي طلب يتأكد من متجر توصيله سحابة هيتوزع على المناديب المتاحين تلقائي.', ok: 'تشغيل')) return;
    await _guard(() async => Api.i.post('courier-toggle', {'enabled': v}), done: v ? 'النظام اشتغل' : 'النظام اتقفل');
  }

  Widget _card(Map<String, dynamic> k) {
    final active = k['is_active'] == true;
    final bal = (k['balance'] as Map?)?.cast<String, dynamic>() ?? {};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('#${k['courier_number']}', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.grey.shade600)),
            Text('${k['name']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text('${k['phone']}', style: TextStyle(color: Colors.grey.shade700)),
            _chip(active ? 'مفعّل' : 'موقوف', active ? Colors.green : Colors.red),
            if (active) _chip(k['is_available'] == true ? 'متاح' : 'مش متاح', k['is_available'] == true ? Colors.green : Colors.grey),
            if (k['current_order_id'] != null) _chip('معاه طلب', Colors.orange),
          ]),
          const SizedBox(height: 4),
          Text('طلبات مسلّمة: ${k['delivered_count'] ?? 0}   •   آخر موقع: ${k['last_location_at'] == null ? 'مفيش' : dt(k['last_location_at'])}',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
          if (bal.isNotEmpty) ...[const SizedBox(height: 10), BalanceBoxes(bal)],
          const SizedBox(height: 8),
          const Divider(height: 20),
          Row(children: [
            FilledButton.tonalIcon(
                onPressed: () async {
                  await showCourierLedger(context, k);
                  _load();
                },
                icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
                label: const Text('العهدة والتسوية')),
            if (k['current_order_id'] != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: OutlinedButton.icon(
                    onPressed: () => showCourierLocation(context, '${k['current_order_id']}'),
                    icon: const Icon(Icons.place_outlined, size: 18),
                    label: const Text('مكانه')),
              ),
            const Spacer(),
            PopupMenuButton<String>(
              tooltip: 'المزيد',
              onSelected: (v) {
                if (v == 'edit') _edit(k);
                if (v == 'code') _newCode(k);
                if (v == 'toggle') _toggleActive(k);
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('تعديل البيانات')),
                const PopupMenuItem(value: 'code', child: Text('كود تفعيل جديد')),
                PopupMenuItem(value: 'toggle', child: Text(active ? 'إيقاف المندوب' : 'تفعيل المندوب')),
              ],
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _chip(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: c.withValues(alpha: .13), borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('المناديب', actions: [
        SearchBox(hint: 'بحث بالاسم أو التليفون أو رقم المندوب', onChanged: (v) => setState(() => _q = v.trim())),
        IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        FilledButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('مندوب جديد')),
      ]),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final all = ((j as Map)['couriers'] as List).cast<Map<String, dynamic>>();
            final enabled = j['enabled'] == true;
            final rows = all.where((k) => _q.isEmpty || '${k['courier_number']} #${k['courier_number']} ${k['name']} ${k['phone']}'.contains(_q)).toList();
            return ListView(padding: pagePad(context, top: 8), children: [
              Card(
                child: SwitchListTile(
                  value: enabled,
                  onChanged: _setEnabled,
                  title: Row(children: [
                    const Text('تشغيل نظام المناديب', style: TextStyle(fontWeight: FontWeight.w800)),
                    infoTip('وهو مقفول: مفيش أي طلب بيتوزع على مناديب وكل حاجة شغالة زي ما كانت. وهو شغال: أي طلب يتأكد من متجر توصيله سحابة بيتعرض على أقرب مندوب متاح، ولو مرد خلال دقيقة بيروح للي بعده.'),
                  ]),
                  subtitle: Text(enabled ? 'شغال' : 'مقفول'),
                ),
              ),
              if (rows.isEmpty) emptyState(all.isEmpty ? 'مفيش مناديب لسه. دوس «مندوب جديد».' : 'مفيش نتيجة'),
              for (final k in rows) _card(k),
            ]);
          },
        ),
      ),
    ]);
  }
}
