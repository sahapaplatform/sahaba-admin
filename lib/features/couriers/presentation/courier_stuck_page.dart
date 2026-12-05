import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import 'courier_location.dart';

/// شاشة "طلبات محتاجة تدخل": طلبات مناديب محتاجة الأدمن (متعطل، أكواد غلط، مشكلة في المتجر، مرتجع لسه متأكدش).
/// الداتا: GET admin/courier-stuck، POST admin/orders/:id/{reassign|close|reset-attempts}.
class CourierStuckPage extends StatefulWidget {
  const CourierStuckPage({super.key});
  @override
  State<CourierStuckPage> createState() => _CourierStuckPageState();
}

const _reasonAr = {
  'fail_request': 'طلب فشل: المندوب بيقول العميل مبيردش أو رفض الاستلام',
  'no_arrival': 'متعطل: المندوب ملحقش يوصل المتجر',
  'code_locked': 'الطلب اتقفل: ٥ أكواد غلط',
  'store_problem': 'مشكلة في المتجر (المندوب بلّغ)',
  'awaiting_return': 'طلب فاشل: مستني المتجر يأكد استلام المرتجع',
  'no_courier': 'مفيش مندوب خد الطلب: محتاج إسناد يدوي',
  'max_offers': 'الطلب اتعرض على المناديب ومحدش قبله: محتاج إسناد يدوي',
  'no_eligible': 'كل المناديب المتاحين رفضوا الطلب أو معدّوا الوقت: محتاج إسناد يدوي',
};

class _CourierStuckPageState extends State<CourierStuckPage> {
  Future<dynamic>? _f;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = Api.i.get('courier-stuck'));

  Future<void> _run(Future<void> Function() fn, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await fn();
      if (mounted) toast(context, done);
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reassign(Map<String, dynamic> o) async {
    final j = await Api.i.get('couriers') as Map;
    final list = (j['couriers'] as List)
        .cast<Map<String, dynamic>>()
        .where((k) => k['is_active'] == true && k['is_available'] == true && k['current_order_id'] == null && k['id'] != o['courier_id'])
        .toList();
    if (!mounted) return;
    if (list.isEmpty) {
      toast(context, 'مفيش مندوب متاح دلوقتي', error: true);
      return;
    }
    String? pick;
    final ok = await showDialogChecked(
      () => pick == null ? 'اختار مندوب' : null,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text('إعادة إسناد الطلب #${o['order_number']}'),
          content: SizedBox(
            width: 380,
            child: DropdownButtonFormField<String>(
              initialValue: pick,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'المندوب (المتاحين بس)'),
              items: [for (final k in list) DropdownMenuItem(value: '${k['id']}', child: Text('#${k['courier_number']}  ${k['name']}  •  ${k['phone']}'))],
              onChanged: (v) => set(() => pick = v),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('إسناد')),
          ],
        ),
      ),
    );
    if (ok != true || pick == null) return;
    await _run(() async => Api.i.post('orders/${o['order_id']}/reassign', {'courier_id': pick}), 'اتسند للمندوب الجديد');
  }

  Future<void> _close(Map<String, dynamic> o) async {
    if (!await confirmDialog(context, 'قفل الطلب #${o['order_number']}؟ هيتلغي ويتحرر المندوب، ولو لسه ما استلمش بيتحسبله مشوار الاستلام في العهدة. لو المندوب استلم الطلب خلاص، اقفله من مسار الفشل مش من هنا.', ok: 'قفل الطلب')) return;
    await _run(() async => Api.i.post('orders/${o['order_id']}/close', {}), 'اتقفل');
  }

  Future<void> _failDecision(Map<String, dynamic> o, bool approve) async {
    final ok = await confirmDialog(
        context,
        approve
            ? 'موافقة على فشل الطلب #${o['order_number']}؟ الطلب هيتقفل فاشل ويرجع للتاجر بكود مرتجع، وأجر المندوب هيتحسب بقواعد الفشل الحالية. المندوب هيوصله إشعار بالموافقة.'
            : 'رفض فشل الطلب #${o['order_number']}؟ المندوب هيكمّل التوصيل وهتوصله ملاحظة بالرفض.',
        ok: approve ? 'موافقة على الفشل' : 'رفض');
    if (!ok) return;
    await _run(() async => Api.i.post('orders/${o['order_id']}/fail-decision', {'approve': approve}), approve ? 'اتوافق على الفشل' : 'الفشل اترفض');
  }

  Future<void> _reset(Map<String, dynamic> o) async {
    final d = '${o['detail']}';
    final purpose = d == 'delivery' ? 'delivery' : d == 'return' ? 'return' : 'pickup';
    if (!await confirmDialog(context, 'صفّر محاولات الكود للطلب #${o['order_number']}؟ اتأكد بالتليفون الأول إن المندوب عند المتجر أو العميل فعلاً.', ok: 'تصفير')) return;
    await _run(() async => Api.i.post('orders/${o['order_id']}/reset-attempts', {'purpose': purpose}), 'اتصفّرت المحاولات');
  }

  Widget _card(Map<String, dynamic> o) {
    final reason = '${o['reason']}';
    final mins = numOf(o['minutes']).toInt();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('طلب #${o['order_number']}  •  ${o['courier_name'] ?? 'لسه مفيش مندوب'}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(height: 4),
          Text(_reasonAr[reason] ?? reason, style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.w700)),
          if (reason == 'store_problem' && '${o['detail'] ?? ''}'.isNotEmpty) Text('الملاحظة: ${o['detail']}'),
          if (reason == 'max_offers' && '${o['detail'] ?? ''}'.isNotEmpty) Text('عدد العروض: ${o['detail']}'),
          Text('بقاله $mins دقيقة   •   آخر موقع للمندوب: ${o['last_location_at'] == null ? 'مفيش' : dt(o['last_location_at'])}',
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: [
            if (o['courier_id'] != null)
            OutlinedButton.icon(
                onPressed: () => showCourierLocation(context, '${o['order_id']}'),
                icon: const Icon(Icons.place_outlined, size: 18),
                label: const Text('مكان المندوب')),
            if (reason == 'fail_request')
              FilledButton(
                  onPressed: _busy ? null : () => _failDecision(o, true),
                  style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                  child: const Text('موافقة على الفشل')),
            if (reason == 'fail_request')
              OutlinedButton(onPressed: _busy ? null : () => _failDecision(o, false), child: const Text('رفض')),
            if (reason == 'code_locked')
              OutlinedButton(onPressed: _busy ? null : () => _reset(o), child: const Text('تصفير المحاولات')),
            if (reason != 'awaiting_return')
              OutlinedButton(onPressed: _busy ? null : () => _reassign(o), child: const Text('إعادة إسناد')),
            if (o['pickup_verified_at'] == null)
              OutlinedButton(
                  onPressed: _busy ? null : () => _close(o),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                  child: const Text('قفل الطلب')),
          ]),
          if (o['pickup_verified_at'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('المندوب استلم الطلب خلاص: مفيش إغلاق مباشر. لو الطلب فشل، «موافقة على الفشل» ثم كود الإرجاع وتأكيد المتجر.',
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700)),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PageHeader('طلبات محتاجة تدخل', actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]),
      Expanded(
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final rows = ((j as Map)['orders'] as List).cast<Map<String, dynamic>>();
            if (rows.isEmpty) return emptyState('مفيش طلبات محتاجة تدخل. كله ماشي.');
            return ListView(padding: pagePad(context, top: 8), children: [for (final o in rows) _card(o)]);
          },
        ),
      ),
    ]);
  }
}
