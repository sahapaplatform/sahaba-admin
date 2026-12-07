import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';
import '../state/subscription_cubit.dart';

/// حوار اشتراك المتجر: بيرسم SubscriptionState بس، وكل تغيير بيروح للـSubscriptionCubit.
class RestaurantSubForm extends StatelessWidget {
  final List<Map<String, dynamic>> plans;
  final Map<String, dynamic> r;
  final Map<String, dynamic>? cur;
  const RestaurantSubForm(this.plans, this.r, this.cur, {super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SubscriptionCubit('${r['id']}', plans, cur),
    child: _SubDialog(r: r),
  );
}

class _SubDialog extends StatefulWidget {
  final Map<String, dynamic> r;
  const _SubDialog({required this.r});

  @override
  State<_SubDialog> createState() => _SubDialogState();
}

class _SubDialogState extends State<_SubDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickEnd() async {
    final c = context.read<SubscriptionCubit>();
    final d = await showDatePicker(
      context: context,
      initialDate:
          c.state.customEnd ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (d != null) c.setCustomEnd(d);
  }

  Future<void> _go(String mode) async {
    final c = context.read<SubscriptionCubit>();
    final s = c.state;
    final problem = c.validate();
    if (problem != null) {
      toast(context, problem, error: true);
      return;
    }
    final label = mode == 'renew' ? kRenew : kChangePlan;
    final fee = s.fee;
    final sure = await confirmDialog(
      context,
      mode == 'renew'
          ? 'هيتمد الاشتراك الحالي بنفس شروطه وتتسجل الرسوم (${money(fee)}) في كشف الحساب. تكمل؟'
          : s.cur != null && s.curLive
          ? 'الاشتراك الحالي هيتقفل دلوقتي والباقة الجديدة تبدأ فورا${fee > 0 ? ' وتتسجل رسوم ${money(fee)}' : ''}. الطلبات اللي اتسلّمت قبل كده بتفضل بشروطها القديمة. تكمل؟'
          : 'هيبدأ اشتراك جديد دلوقتي${fee > 0 ? ' وتتسجل رسوم ${money(fee)}' : ''}. تكمل؟',
      ok: label,
    );
    if (!sure) return;
    final err = await c.submit(mode, note: _note.text.trim());
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context, true);
    } else {
      toast(context, err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, s) {
        final c = s.cur;
        final active = s.plans
            .where((p) => p['is_active'] == true || p['id'] == s.plan)
            .toList();
        final p = s.planRow;
        return AlertDialog(
          title: Text('اشتراك ${widget.r['name']}'),
          content: SizedBox(
            width: AppSizes.dialogMd,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HelpText(kSubscriptionSectionTip),
                  if (c != null) ...[
                    const SectionTitle(kCurrentSubscription, kActiveOnStoreTip),
                    Text(
                      '${c['plan_name_snapshot']}  •  ${c['status'] == 'active' && s.curLive
                          ? kOn
                          : c['status'] == 'cancelled'
                          ? kCancelledStatus
                          : kExpired}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      planTerms(c),
                      style: const TextStyle(
                        color: kInkSoft,
                        fontSize: AppText.sizeXs,
                      ),
                    ),
                    Text(
                      'من ${dOnly(c['starts_at'])} إلى ${dOnly(c['ends_at'])}${numOf(c['grace_days']) > 0 ? ' (+${c['grace_days']} يوم سماح)' : ''}',
                      style: const TextStyle(
                        color: kInkSoft,
                        fontSize: AppText.sizeXs,
                      ),
                    ),
                  ],
                  const SectionTitle(kNewPlan, kPickPlanAndDuration),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: s.plan,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: kPlan,
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final x in active)
                        DropdownMenuItem(
                          value: x['id'] as String,
                          child: Text(
                            '${x['name']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) =>
                        context.read<SubscriptionCubit>().selectPlan(v),
                  ),
                  if (p != null)
                    HelpText(
                      '${kBillingTypes[p['billing_type']]}: ${planTerms(p)}',
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(kDuration),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final m in {1, 3, 6, 12, s.months})
                        ChoiceChip(
                          label: Text(m == 12 ? kYear : '$m شهر'),
                          selected: s.customEnd == null && s.months == m,
                          onSelected: (_) =>
                              context.read<SubscriptionCubit>().selectMonths(m),
                        ),
                      ChoiceChip(
                        label: Text(
                          s.customEnd == null
                              ? kFixedDate
                              : 'لحد ${dOnly(s.customEnd!.toIso8601String())}',
                        ),
                        selected: s.customEnd != null,
                        onSelected: (_) => _pickEnd(),
                      ),
                    ],
                  ),
                  HelpText(
                    s.customEnd == null
                        ? 'الاشتراك بيبدأ دلوقتي وينتهي بعد المدة دي.${p != null && s.months >= 12 && numOf(p['annual_discount_percent']) > 0 ? ' فيه خصم سنوي ${numOf(p['annual_discount_percent'])}%.' : ''}'
                        : kFixedEndDateTip,
                  ),
                  if (p != null &&
                      (p['billing_type'] == 'flat_monthly' ||
                          p['billing_type'] == 'flat_plus_percent'))
                    Text(
                      'الرسوم اللي هتتسجل دلوقتي: ${money(s.fee)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  if (p != null &&
                      p['billing_type'] != 'flat_monthly' &&
                      p['billing_type'] != 'flat_plus_percent')
                    const HelpText(kPlanNoUpfrontTip),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _note,
                    decoration: const InputDecoration(
                      labelText: kPaymentNote,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const HelpText(kSubscriptionNoteTip),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: s.busy ? null : () => Navigator.pop(context, false),
              child: const Text(kClose),
            ),
            if (c != null && s.curLive)
              OutlinedButton(
                onPressed: s.busy ? null : () => _go('renew'),
                child: const Text(kRenewCurrent),
              ),
            FilledButton(
              onPressed: s.busy ? null : () => _go('change'),
              child: Text(
                c != null && s.curLive ? kChangePlan : kSubscriptionStart,
              ),
            ),
          ],
        );
      },
    );
  }
}
