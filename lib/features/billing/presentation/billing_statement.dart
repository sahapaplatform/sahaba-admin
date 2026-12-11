import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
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
                  for (final e in entries)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${kEntryKinds[e['kind']] ?? e['kind']}${e['order_number'] != null ? ' • طلب #${e['order_number']}' : ''}',
                      ),
                      subtitle: Text(
                        '${dt(e['created_at'])}${e['note'] != null ? ' • ${e['note']}' : ''}',
                        style: const TextStyle(fontSize: AppText.sizeXxs),
                      ),
                      trailing: e['kind'] == 'delivery_fee'
                          ? Text(
                              money(e['base_amount']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: kInkSoft,
                              ),
                            )
                          : Text(
                              money(e['amount']),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: numOf(e['amount']) >= 0
                                    ? kDanger
                                    : kBrand,
                              ),
                            ),
                    ),
                ],
              ),
            );
          },
        ));
  }
}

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
}
