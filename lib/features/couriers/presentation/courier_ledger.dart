import 'package:material_ui/material_ui.dart';
import '../../../core/core.dart';
import 'courier_labels.dart';

/// نافذة عهدة مندوب: الصناديق الـ٣ والصافي + سجل الحركات + عهدة بداية / استلام / صرف / تصحيح.
/// الداتا: GET admin/couriers/:id/ledger و POST admin/couriers/:id/entries (type, amount, note).
/// الحركات مبتتعدلش ولا بتتمسح: التصحيح بحركة جديدة.
Future<void> showCourierLedger(BuildContext context, Map<String, dynamic> courier) {
  return showDialog<void>(context: context, builder: (_) => _LedgerDialog(courier));
}

class _LedgerDialog extends StatefulWidget {
  final Map<String, dynamic> courier;
  const _LedgerDialog(this.courier);
  @override
  State<_LedgerDialog> createState() => _LedgerDialogState();
}

class _LedgerDialogState extends State<_LedgerDialog> {
  Future<dynamic>? _f;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _f = Api.i.get('couriers/${widget.courier['id']}/ledger'));

  Future<void> _entry(String type, String title, String hint, {bool needNote = false, num? suggest}) async {
    final amt = TextEditingController(text: suggest == null ? '' : '${suggest.abs()}');
    final note = TextEditingController();
    var neg = false;
    final ok = await showDialogChecked(
      () {
        final v = num.tryParse(amt.text.trim());
        if (v == null || v <= 0) return 'اكتب مبلغ صحيح';
        if (needNote && note.text.trim().length < 3) return 'اكتب سبب التصحيح';
        return null;
      },
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 380,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(hint, style: TextStyle(color: Colors.grey.shade700, height: 1.5)),
              numField(amt, 'المبلغ (ج.م)'),
              TextField(controller: note, decoration: InputDecoration(labelText: needNote ? 'السبب (لازم)' : 'ملاحظة (اختياري)')),
              if (type == 'adjustment')
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: neg,
                    onChanged: (v) => set(() => neg = v),
                    title: const Text('خصم من اللي معاه (سحابة مدينة له أكتر)')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تسجيل')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final v = num.parse(amt.text.trim());
    setState(() => _busy = true);
    try {
      await Api.i.post('couriers/${widget.courier['id']}/entries', {
        'type': type,
        'amount': type == 'adjustment' && neg ? -v : v,
        'note': note.text.trim(),
      });
      if (mounted) toast(context, 'اتسجلت');
      _load();
    } catch (e) {
      if (mounted) toast(context, errText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('عهدة ${widget.courier['name']}'),
      content: SizedBox(
        width: 640,
        height: 520,
        child: Loader<dynamic>(
          future: _f,
          onRetry: _load,
          builder: (j) {
            final bal = ((j as Map)['balance'] as Map).cast<String, dynamic>();
            final rows = (j['entries'] as List).cast<Map<String, dynamic>>();
            final net = numOf(bal['net']);
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              BalanceBoxes(bal),
              if (bal['open_order'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('معاه طلب مفتوح دلوقتي: حركاته مش داخلة في الرصيد لحد ما الطلب يتقفل.',
                      style: TextStyle(fontSize: 12.5, color: Colors.orange.shade800)),
                ),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 6, children: [
                OutlinedButton(
                    onPressed: _busy ? null : () => _entry('float', 'عهدة بداية', 'فلوس صرفتها له كاش عشان يدفع للمتاجر. بترجع في التسوية.'),
                    child: const Text('عهدة بداية')),
                FilledButton(
                    onPressed: _busy || net <= 0
                        ? null
                        : () => _entry('settlement_received', 'استلمت منه', 'المبلغ اللي استلمته كاش منه. بيتخصم من اللي معاه.', suggest: net),
                    child: const Text('استلمت منه')),
                FilledButton(
                    onPressed: _busy || net >= 0
                        ? null
                        : () => _entry('settlement_paid', 'صرفت له', 'المبلغ اللي صرفته له من اللي سحابة مدينة بيه.', suggest: net),
                    child: const Text('صرفت له')),
                TextButton(
                    onPressed: _busy ? null : () => _entry('adjustment', 'تصحيح', 'حركة تصحيح بسبب مكتوب. مفيش تعديل أو مسح لحركة قديمة.', needNote: true),
                    child: const Text('تصحيح')),
              ]),
              const Divider(height: 24),
              Expanded(
                child: rows.isEmpty
                    ? emptyState('مفيش حركات لسه')
                    : ListView.separated(
                        itemCount: rows.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final e = rows[i];
                          final a = numOf(e['amount']);
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('${kEntryTypeAr[e['entry_type']] ?? e['entry_type']}${e['order_number'] == null ? '' : '  •  طلب #${e['order_number']}'}'),
                            subtitle: Text('${kBucketAr[e['bucket']] ?? ''}  •  ${dt(e['created_at'])}${(e['note'] ?? '').toString().isEmpty ? '' : '  •  ${e['note']}'}'),
                            trailing: Text(a > 0 ? '+${money(a)}' : money(a),
                                style: TextStyle(fontWeight: FontWeight.w800, color: a > 0 ? Colors.orange.shade800 : Colors.green.shade700)),
                          );
                        },
                      ),
              ),
            ]);
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))],
    );
  }
}
