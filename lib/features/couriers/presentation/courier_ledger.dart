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
        if (v == null || v <= 0) return kAmountInvalid;
        if (needNote && note.text.trim().length < 3) return kCorrectionReasonEmpty;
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
              numField(amt, kAmountEgp),
              TextField(controller: note, decoration: InputDecoration(labelText: needNote ? kReasonRequired : kNoteOptional)),
              if (type == 'adjustment')
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: neg,
                    onChanged: (v) => set(() => neg = v),
                    title: const Text(kDeductFromHim)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(kAuditActionCancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text(kLog)),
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
      if (mounted) toast(context, kLogged);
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
                  child: Text(kHasOpenOrderTip,
                      style: TextStyle(fontSize: 12.5, color: Colors.orange.shade800)),
                ),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 6, children: [
                OutlinedButton(
                    onPressed: _busy ? null : () => _entry('float', kOpeningCustody, kFoodCashBoxTip),
                    child: const Text(kOpeningCustody)),
                FilledButton(
                    onPressed: _busy || net <= 0
                        ? null
                        : () => _entry('settlement_received', kReceivedFromHim, kCashReceivedTip, suggest: net),
                    child: const Text(kReceivedFromHim)),
                FilledButton(
                    onPressed: _busy || net >= 0
                        ? null
                        : () => _entry('settlement_paid', kPaidToHim, kCashPaidTip, suggest: net),
                    child: const Text(kPaidToHim)),
                TextButton(
                    onPressed: _busy ? null : () => _entry('adjustment', kCorrection, kCorrectionTip, needNote: true),
                    child: const Text(kCorrection)),
              ]),
              const Divider(height: 24),
              Expanded(
                child: rows.isEmpty
                    ? emptyState(kNoEntriesYet)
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
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text(kClose))],
    );
  }
}
