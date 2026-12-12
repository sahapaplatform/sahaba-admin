import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../merchant_money/domain/merchant_money.dart';
import '../../merchant_money/presentation/merchant_money_section.dart';
import '../../plans/presentation/billing_labels.dart';
import '../domain/billing_statement_repo.dart';
import '../domain/merchant_due.dart';
import 'merchant_due_block.dart';
import '../state/billing_statement_cubit.dart';

class BillingStatement extends StatelessWidget {
  final Map<String, dynamic> r;

  /// بيتبدّل بـfake فى الاختبارات.
  final BillingStatementRepo? repo;
  const BillingStatement(this.r, {super.key, this.repo});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => BillingStatementCubit(
      restaurantId: '${r['restaurant_id']}',
      repo: repo,
    ),
    child: _BillingStatementView(r),
  );
}

class _BillingStatementView extends StatelessWidget {
  final Map<String, dynamic> r;
  const _BillingStatementView(this.r);

  Future<void> _entry(BuildContext context, bool settle, num balance) async {
    final cubit = context.read<BillingStatementCubit>();
    final amount = TextEditingController(
      text: settle && balance != 0 ? balance.abs().toStringAsFixed(2) : '',
    );
    final note = TextEditingController();
    final ok = await showDialogChecked(
      () {
        final a = num.tryParse(amount.text.trim());
        if (a == null || a == 0) return kAmountInvalid;
        if (settle && a < 0) return kSettlementAmountInvalid;
        if (!settle && note.text.trim().isEmpty) {
          return kManualAdjustmentReasonRequired;
        }
        return null;
      },
      context: context,
      builder: (c) => FormDialog(
title: settle
              ? (balance < 0 ? kRecordStorePayout : kRecordSettlementReceive)
              : kManualAdjustmentTitle,
width:  AppSizes.square,
scroll: false,
cancelLabel: kAuditActionCancel,
confirmLabel: kClose,
onConfirm: () => Navigator.pop(context),
child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HelpText(
                  settle
                      ? (balance < 0 ? kStorePayoutLogTip : kCashReceivedLogTip)
                      : kManualAdjustmentTip,
                ),
                TextField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(
                    labelText: settle
                        ? (balance < 0 ? kTransferredAmount : kReceivedAmount)
                        : kAmountSigned,
                    border: const OutlineInputBorder(),
                  ),
                ),
                HelpText(settle ? kSettlementAmountTip : kAmountSignExample),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: note,
                  decoration: InputDecoration(
                    labelText: settle ? kNoteOptional : kReasonRequiredBilling,
                    border: const OutlineInputBorder(),
                  ),
                ),
                HelpText(settle ? kSettlementNoteExample : kAdjustmentNoteTip),
              ],
            )),
    );
    if (ok != true) return;
    final res = await cubit.record(
      settle: settle,
      amount: num.parse(amount.text.trim()),
      note: note.text.trim(),
    );
    if (context.mounted) toast(context, res.$1, error: res.$2);
  }

  /// سداد صف تسوية موجود: المبلغ جاي من الصف، والدالة بتسجّل الدفعة والقيد المقابل.
  Future<void> _settle(BuildContext context, Map<String, dynamic> e) async {
    final cubit = context.read<BillingStatementCubit>();
    final ok = await showDialog<String>(
      context: context,
      builder: (c) => _SettleDialog(
        entry: e,
        onSave: (method, reference, paidAt) => cubit.settle(
          entryId: '${e['id']}',
          method: method,
          reference: reference,
          paidAt: paidAt,
        ),
      ),
    );
    if (ok != null && context.mounted) toast(context, kSettlementPaidSaved);
  }

  /// صف التسوية لازم يقول مدفوعة ولا لأ، وبإيه وامتى — والدفعة المرتبطة لو موجودة.
  static bool _needsPay(Map<String, dynamic> e) =>
      e['kind'] == 'settlement' && e['paid_at'] == null;

  String _entrySub(Map<String, dynamic> e) {
    final parts = <String>[dt(e['created_at'])];
    final note = '${e['note'] ?? ''}'.trim();
    if (note.isNotEmpty) parts.add(note);
    if (e['kind'] == 'settlement') {
      if (e['paid_at'] == null) {
        parts.add(kSettlementNotPaid);
      } else {
        final m = moneyMethods['${e['method']}'] ?? '${e['method'] ?? ''}';
        final ref = '${e['payment_reference'] ?? ''}'.trim();
        parts.add('$m${ref.isEmpty ? '' : ' • $ref'} • ${dt(e['paid_at'])}');
      }
    }
    return parts.join(' • ');
  }

  Widget? _linkedPayment(Map<String, dynamic> e) {
    if (e['kind'] != 'settlement' || e['payment_amount'] == null) return null;
    final ref = '${e['payment_reference_ref'] ?? ''}'.trim();
    return Text(
      '$kLinkedPaymentLabel: ${money(e['payment_amount'])} • ${moneyDirectionLabel('${e['payment_direction'] ?? ''}')}${ref.isEmpty ? '' : ' • $ref'} • ${dt(e['payment_paid_at'])}',
      style: const TextStyle(fontSize: AppText.sizeXxs, color: kInkSoft),
    );
  }

  Widget _entryTile(BuildContext context, Map<String, dynamic> e) {
    final linked = _linkedPayment(e);
    final delivery = e['kind'] == 'delivery_fee';
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        '${kEntryKinds[e['kind']] ?? e['kind']}${e['order_number'] != null ? ' • طلب #${e['order_number']}' : ''}',
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _entrySub(e),
            style: const TextStyle(fontSize: AppText.sizeXxs),
          ),
          ?linked,
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_needsPay(e))
            TextButton(
              onPressed: () => _settle(context, e),
              child: const Text(kSettlementPayButton),
            ),
          Text(
            money(delivery ? e['base_amount'] : e['amount']),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: delivery
                  ? kInkSoft
                  : (numOf(e['amount']) >= 0 ? kDanger : kBrand),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = context.select((BillingStatementCubit c) => c.state);
    return FormDialog(
title: 'كشف حساب ${r['name']}',
width: AppSizes.square,
scroll: false,
cancelLabel: kAuditActionCancel,
confirmLabel: kLog,
child: FutureBuilder<Map<String, dynamic>>(
          future: st.data,
          builder: (c, s) {
            if (s.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 120,
                child: AppSpinner.page(),
              );
            }
            if (s.hasError) return Text(errText(s.error!));
            final d = s.data!;
            final sub = d['subscription'] as Map<String, dynamic>?;
            final totals = (d['month_totals'] as Map).cast<String, dynamic>();
            final entries = (d['entries'] as List).cast<Map<String, dynamic>>();
            return _StatementBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    numOf(d['balance']) < 0
                        ? 'المستحق للمتجر عند سحابة: ${money(-numOf(d['balance']))}'
                        : 'المستحق على المتجر: ${money(d['balance'])}',
                    style: TextStyle(
                      fontSize: AppText.sizeXl,
                      fontWeight: FontWeight.bold,
                      color: numOf(d['balance']) < 0 ? kBrand : null,
                    ),
                  ),
                  HelpText(
                    numOf(d['balance']) < 0
                        ? kSahabaPaysStoreTip
                        : kStoreBalanceTotalTip,
                  ),
                  MerchantDueBlock(MerchantDue.from(d['merchant_due'])),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            _entry(context, true, numOf(d['balance'])),
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text(kRecordSettlement),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _entry(context, false, 0),
                        icon: const Icon(Icons.tune),
                        label: const Text(kManualAdjustment),
                      ),
                    ],
                  ),
                  const SectionTitle(
                    kCurrentSubscription,
                    kSubscriptionTermsTip,
                  ),
                  if (sub == null)
                    const Text(kOverviewNoSubscription)
                  else ...[
                    Text(
                      '${sub['plan_name']} • ${kBillingTypes[sub['billing_type']] ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      planTerms({
                        ...sub,
                        'monthly_price_snapshot': sub['monthly_price'],
                      }),
                      style: const TextStyle(
                        fontSize: AppText.sizeXs,
                        color: kInkSoft,
                      ),
                    ),
                    Text(
                      'من ${dOnly(sub['starts_at'])} إلى ${dOnly(sub['ends_at'])}',
                      style: const TextStyle(
                        fontSize: AppText.sizeXs,
                        color: kInkSoft,
                      ),
                    ),
                    if (sub['monthly_order_cap'] != null)
                      Text(
                        'الطلبات المستخدمة من السقف: ${sub['orders_used']} / ${sub['monthly_order_cap']}',
                        style: const TextStyle(fontSize: AppText.sizeXs),
                      ),
                  ],
                  SectionTitle(
                    'الشهر ده (${'${d['month']}'.substring(0, 7)})',
                    'طلبات اتسلّمت: ${d['delivered_orders']} • مبيعات الأكل بعد الخصم: ${money(d['delivered_food_total'])}',
                  ),
                  if (numOf(d['restaurant_discount_total']) > 0 ||
                      numOf(d['platform_discount_total']) > 0)
                    HelpText(
                      'خصومات المطعم: ${money(d['restaurant_discount_total'])} (بيتحملها المطعم) • خصومات سحابة: ${money(d['platform_discount_total'])} (بترجع للمطعم كاملة) • أساس العمولة: ${money(d['commission_base_total'])}',
                    ),
                  // السطرين تحت مجموعتين مختلفتين (شريك مقابل توصيل سحابة)، والنص
                  // لازم يفرّقهم — قبل كده الاتنين كانوا بيقولوا «توصيل سحابة»
                  // فالتاجر كان بيقراهم كتناقض في نفس الشهر.
                  if (numOf(d['partner_delivered_orders']) > 0)
                    HelpText(
                      'طلبات المتجر وصّل بنفسه: ${d['partner_delivered_orders']} • مبيعات الأكل المتجمعة للمتجر: ${money(d['partner_food_total'])} • تتحول له آخر الشهر ناقص العمولة',
                    ),
                  if (numOf(d['platform_delivered_orders']) > 0)
                    HelpText(
                      'طلبات توصيل سحابة: ${d['platform_delivered_orders']} • رسوم التوصيل بتاعتها ${money(d['platform_delivery_fee_total'])} لسحابة • فلوس الأكل اتدفعت للمتجر عند الاستلام من المندوب',
                    ),
                  if (totals.isEmpty) const HelpText(kBillingEmptyMonth),
                  for (final e in totals.entries)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(kEntryKinds[e.key] ?? e.key),
                      subtitle: Text(
                        kEntryKindHelp[e.key] ?? '',
                        style: const TextStyle(fontSize: AppText.sizeXxs),
                      ),
                      trailing: Text(
                        money(e.value),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  MerchantMoneySection(restaurantId: '${r['restaurant_id']}'),
                  const SectionTitle(kLatestEntries, kLedgerEntriesTip),
                  if (entries.isEmpty) const HelpText(kNoEntriesDot),
                  for (final e in entries) _entryTile(context, e),
                ],
              ),
            );
          },
        ));
  }
}


/// سداد صف تسوية موجود: الطريقة والمرجع والتاريخ. المبلغ جاي من الصف ومش بيتعدّل هنا.
class _SettleDialog extends StatefulWidget {
  const _SettleDialog({required this.entry, required this.onSave});

  final Map<String, dynamic> entry;
  final Future<void> Function(String method, String reference, String paidAt)
  onSave;

  @override
  State<_SettleDialog> createState() => _SettleDialogState();
}

class _SettleDialogState extends State<_SettleDialog> {
  final _reference = TextEditingController();
  String _method = 'bank_transfer';
  late final _paidAt = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  Map<String, String> _errs = const {};
  bool _busy = false;

  @override
  void dispose() {
    _reference.dispose();
    _paidAt.dispose();
    super.dispose();
  }

  Map<String, String> _check() {
    final errs = <String, String>{};
    final ref = _reference.text.trim();
    if (ref.isEmpty) {
      errs['reference'] = kMoneyReferenceRequired;
    } else if (ref.length > 120) {
      errs['reference'] = kMoneyReferenceTooLong;
    }
    final d = _paidAt.text.trim();
    if (d.isNotEmpty && DateTime.tryParse(d) == null) {
      errs['paidAt'] = kMoneyDateInvalid;
    }
    return errs;
  }

  Future<void> _save() async {
    final errs = _check();
    if (errs.isNotEmpty) {
      setState(() => _errs = errs);
      return;
    }
    setState(() {
      _errs = const {};
      _busy = true;
    });
    try {
      await widget.onSave(_method, _reference.text.trim(), _paidAt.text.trim());
      if (mounted) Navigator.pop(context, 'ok');
    } catch (e) {
      if (!mounted) return;
      final msg = moneyErrText(e);
      setState(() {
        _busy = false;
        _errs = msg == kMoneyDuplicateReference ? {'reference': msg} : const {};
      });
      if (msg != kMoneyDuplicateReference) toast(context, msg, error: true);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(kSettlementPayButton),
    content: SizedBox(
      width: AppSizes.dialog,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HelpText(kSettlementPayTip),
            TextField(
              readOnly: true,
              controller: TextEditingController(
                text: money(widget.entry['amount']),
              ),
              decoration: const InputDecoration(
                labelText: kSettlementPayAmountLabel,
              ),
            ),
            DropdownButtonFormField<String>(
              initialValue: _method,
              decoration: const InputDecoration(labelText: kMoneyMethodLabel),
              items: [
                for (final e in moneyMethods.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _method = v ?? _method),
            ),
            TextField(
              controller: _reference,
              decoration: InputDecoration(
                labelText: kMoneyReferenceLabel,
                errorText: _errs['reference'],
              ),
            ),
            TextField(
              controller: _paidAt,
              decoration: InputDecoration(
                labelText: kMoneyDateLabel,
                errorText: _errs['paidAt'],
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text(kAuditActionCancel),
      ),
      FilledButton(onPressed: _busy ? null : _save, child: const Text(kSave)),
    ],
  );

/// جسم الكشف: بيسكرول، ولما يفضل محتوى تحت بيظهر تلاشي وسهم صغير —
/// صف مقطوع في نص كلمة على شاشة فلوس بيبان كأنه عيب.
class _StatementBody extends StatefulWidget {
  final Widget child;
  const _StatementBody({required this.child});

  @override
  State<_StatementBody> createState() => _StatementBodyState();
}

class _StatementBodyState extends State<_StatementBody> {
  final _scroll = ScrollController();
  bool _more = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_sync);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  void _sync() {
    if (!mounted || !_scroll.hasClients) return;
    final more = _scroll.position.pixels < _scroll.position.maxScrollExtent - 4;
    if (more != _more) setState(() => _more = more);
  }

  @override
  void dispose() {
    _scroll.removeListener(_sync);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // لون الحوار نفسه: تلاشي من نفس اللون مش من شفاف، وإلا Gradient بيطلع رمادي.
    final bg = Theme.of(context).dialogTheme.backgroundColor ??
        Theme.of(context).colorScheme.surfaceContainerHigh;
    return Stack(
      children: [
        SingleChildScrollView(controller: _scroll, child: widget.child),
        if (_more)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.only(top: 20, bottom: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [bg.withValues(alpha: 0), bg],
                  ),
                ),
                child: const Icon(Icons.keyboard_arrow_down, size: 20),
              ),
            ),
          ),
      ],
    );
  }
 origin/main
}
