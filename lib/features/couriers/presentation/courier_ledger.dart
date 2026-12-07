import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../domain/courier_ledger_repo.dart';
import '../state/courier_ledger_cubit.dart';
import 'courier_labels.dart';

/// نافذة عهدة مندوب: الصناديق الـ٣ والصافي + سجل الحركات + عهدة بداية / استلام / صرف / تصحيح.
/// الداتا: GET admin/couriers/:id/ledger و POST admin/couriers/:id/entries (type, amount, note).
/// الحركات مبتتعدلش ولا بتتمسح: التصحيح بحركة جديدة.
Future<void> showCourierLedger(
  BuildContext context,
  Map<String, dynamic> courier, {
  CourierLedgerRepo? repo,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _LedgerDialog(courier, repo: repo),
  );
}

/// النافذة بترسم CourierLedgerState بس، والنداءات كلها فى CourierLedgerCubit.
class _LedgerDialog extends StatelessWidget {
  final Map<String, dynamic> courier;

  /// بيتسجّل بـget_it فى التطبيق، وبيتبدّل بـfake فى الاختبارات.
  final CourierLedgerRepo? repo;
  const _LedgerDialog(this.courier, {this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CourierLedgerCubit('${courier['id']}', repo: repo),
    child: _LedgerBody(courier: courier),
  );
}

class _LedgerBody extends StatelessWidget {
  final Map<String, dynamic> courier;
  const _LedgerBody({required this.courier});

  Future<void> _entry(
    BuildContext context,
    String type,
    String title,
    String hint, {
    bool needNote = false,
    num? suggest,
  }) async {
    final cubit = context.read<CourierLedgerCubit>();
    final amt = TextEditingController(
      text: suggest == null ? '' : '${suggest.abs()}',
    );
    final note = TextEditingController();
    var neg = false;
    final ok = await showDialogChecked(
      () {
        final v = num.tryParse(amt.text.trim());
        if (v == null || v <= 0) return kAmountInvalid;
        if (needNote && note.text.trim().length < 3) {
          return kCorrectionReasonEmpty;
        }
        return null;
      },
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: AppSizes.panelLg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hint,
                  style: TextStyle(color: kInkSoft, height: 1.5),
                ),
                numField(amt, kAmountEgp),
                TextField(
                  controller: note,
                  decoration: InputDecoration(
                    labelText: needNote ? kReasonRequired : kNoteOptional,
                  ),
                ),
                if (type == 'adjustment')
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: neg,
                    onChanged: (v) => set(() => neg = v),
                    title: const Text(kDeductFromHim),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(kAuditActionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(kLog),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final res = await cubit.addEntry(
      type: type,
      amount: num.parse(amt.text.trim()),
      note: note.text,
      neg: neg,
    );
    if (res != null && context.mounted) toast(context, res.$1, error: res.$2);
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<CourierLedgerCubit, CourierLedgerState>(
    builder: (context, s) => AlertDialog(
      title: Text('عهدة ${courier['name']}'),
      content: SizedBox(
        width: AppSizes.canvas,
        height: AppSizes.dialogLg,
        child: Loader<dynamic>(
          future: s.future,
          onRetry: context.read<CourierLedgerCubit>().reload,
          builder: (j) {
            final bal = ((j as Map)['balance'] as Map).cast<String, dynamic>();
            final rows = (j['entries'] as List).cast<Map<String, dynamic>>();
            final net = numOf(bal['net']);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BalanceBoxes(bal),
                if (bal['open_order'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      kHasOpenOrderTip,
                      style: TextStyle(
                        fontSize: AppText.sizeXs,
                        color: kAmberInk,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton(
                      onPressed: s.busy
                          ? null
                          : () => _entry(
                              context,
                              'float',
                              kOpeningCustody,
                              kFoodCashBoxTip,
                            ),
                      child: const Text(kOpeningCustody),
                    ),
                    FilledButton(
                      onPressed: s.busy || net <= 0
                          ? null
                          : () => _entry(
                              context,
                              'settlement_received',
                              kReceivedFromHim,
                              kCashReceivedTip,
                              suggest: net,
                            ),
                      child: const Text(kReceivedFromHim),
                    ),
                    FilledButton(
                      onPressed: s.busy || net >= 0
                          ? null
                          : () => _entry(
                              context,
                              'settlement_paid',
                              kPaidToHim,
                              kCashPaidTip,
                              suggest: net,
                            ),
                      child: const Text(kPaidToHim),
                    ),
                    TextButton(
                      onPressed: s.busy
                          ? null
                          : () => _entry(
                              context,
                              'adjustment',
                              kCorrection,
                              kCorrectionTip,
                              needNote: true,
                            ),
                      child: const Text(kCorrection),
                    ),
                  ],
                ),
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
                              title: Text(
                                '${kEntryTypeAr[e['entry_type']] ?? e['entry_type']}${e['order_number'] == null ? '' : '  •  طلب #${e['order_number']}'}',
                              ),
                              subtitle: Text(
                                '${kBucketAr[e['bucket']] ?? ''}  •  ${dt(e['created_at'])}${(e['note'] ?? '').toString().isEmpty ? '' : '  •  ${e['note']}'}',
                              ),
                              trailing: Text(
                                a > 0 ? '+${money(a)}' : money(a),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: a > 0
                                      ? kAmberInk
                                      : kSuccessText,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(kClose),
        ),
      ],
    ),
  );
}
