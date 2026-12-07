import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';

/// Start, change or renew a restaurant's subscription.
/// The database closes the old subscription, starts the new one and books the fee in one step.
class RestaurantSubForm extends StatefulWidget {
  final List<Map<String, dynamic>> plans;
  final Map<String, dynamic> r;
  final Map<String, dynamic>? cur;
  const RestaurantSubForm(this.plans, this.r, this.cur, {super.key});
  @override
  State<RestaurantSubForm> createState() => _SubFormState();
}

class _SubFormState extends State<RestaurantSubForm> {
  String? _plan;
  int _months = 1;
  DateTime? _customEnd;
  late final _note = TextEditingController();
  bool _busy = false;

  Map<String, dynamic>? get _planRow {
    for (final p in widget.plans) {
      if (p['id'] == _plan) return p;
    }
    return null;
  }

  bool get _curLive {
    final c = widget.cur;
    if (c == null || c['status'] != 'active') return false;
    final e = DateTime.tryParse('${c['ends_at']}');
    return e != null && e.isAfter(DateTime.now());
  }

  @override
  void initState() {
    super.initState();
    final active = widget.plans.where((p) => p['is_active'] == true).toList();
    final c = widget.cur;
    final same = active.where((p) => p['id'] == c?['plan_id']).toList();
    final first = same.isNotEmpty
        ? same.first
        : (active.isNotEmpty ? active.first : null);
    _plan = first?['id'] as String?;
    _months = (numOf(first?['default_term_months'] ?? 1)).toInt().clamp(1, 60);
  }

  num _fee() {
    final p = _planRow;
    if (p == null) return 0;
    final t = '${p['billing_type']}';
    if (t != 'flat_monthly' && t != 'flat_plus_percent') return 0;
    final price = numOf(p['monthly_price']);
    if (_customEnd != null) {
      final days = _customEnd!.difference(DateTime.now()).inHours / 24;
      return (price * days / 30 * 100).round() / 100;
    }
    final disc = _months >= 12 ? numOf(p['annual_discount_percent']) : 0;
    return (price * _months * (100 - disc) / 100 * 100).round() / 100;
  }

  Future<void> _go(String mode) async {
    if (_plan == null) {
      toast(context, kPickPlan, error: true);
      return;
    }
    if (_customEnd != null && !_customEnd!.isAfter(DateTime.now())) {
      toast(context, kEndMustBeFuture, error: true);
      return;
    }
    final label = mode == 'renew' ? kRenew : kChangePlan;
    final sure = await confirmDialog(
      context,
      mode == 'renew'
          ? 'هيتمد الاشتراك الحالي بنفس شروطه وتتسجل الرسوم (${money(_fee())}) في كشف الحساب. تكمل؟'
          : widget.cur != null && _curLive
          ? 'الاشتراك الحالي هيتقفل دلوقتي والباقة الجديدة تبدأ فورا${_fee() > 0 ? ' وتتسجل رسوم ${money(_fee())}' : ''}. الطلبات اللي اتسلّمت قبل كده بتفضل بشروطها القديمة. تكمل؟'
          : 'هيبدأ اشتراك جديد دلوقتي${_fee() > 0 ? ' وتتسجل رسوم ${money(_fee())}' : ''}. تكمل؟',
      ok: label,
    );
    if (!sure) return;
    setState(() => _busy = true);
    try {
      await Api.i.post(
        'subscriptions',
        {
          'restaurant_id': widget.r['id'],
          'plan_id': _plan,
          'mode': mode,
          'term_months': _customEnd == null ? _months : null,
          'ends_at': _customEnd?.toUtc().toIso8601String(),
          'payment_note': _note.text.trim().isEmpty ? null : _note.text.trim(),
        }..removeWhere((k, v) => v == null),
      );
      Api.i.clearCache();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _pickEnd() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _customEnd ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _customEnd = d);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cur;
    final active = widget.plans
        .where((p) => p['is_active'] == true || p['id'] == _plan)
        .toList();
    final p = _planRow;
    return AlertDialog(
      title: Text('اشتراك ${widget.r['name']}'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HelpText(kSubscriptionSectionTip),
              if (c != null) ...[
                const SectionTitle(kCurrentSubscription, kActiveOnStoreTip),
                Text(
                  '${c['plan_name_snapshot']}  •  ${c['status'] == 'active' && _curLive
                      ? kOn
                      : c['status'] == 'cancelled'
                      ? kCancelledStatus
                      : kExpired}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  planTerms(c),
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                Text(
                  'من ${dOnly(c['starts_at'])} إلى ${dOnly(c['ends_at'])}${numOf(c['grace_days']) > 0 ? ' (+${c['grace_days']} يوم سماح)' : ''}',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
              const SectionTitle(kNewPlan, kPickPlanAndDuration),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _plan,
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
                onChanged: (v) => setState(() {
                  _plan = v;
                  final pr = _planRow;
                  if (pr != null)
                    _months = numOf(pr['default_term_months'])
                        .toInt()
                        .clamp(1, 60);
                }),
              ),
              if (p != null)
                HelpText(
                  '${kBillingTypes[p['billing_type']]}: ${planTerms(p)}',
                ),
              const SizedBox(height: 4),
              const Text(kDuration),
              Wrap(
                spacing: 6,
                children: [
                  for (final m in {1, 3, 6, 12, _months})
                    ChoiceChip(
                      label: Text(m == 12 ? kYear : '$m شهر'),
                      selected: _customEnd == null && _months == m,
                      onSelected: (_) => setState(() {
                        _months = m;
                        _customEnd = null;
                      }),
                    ),
                  ChoiceChip(
                    label: Text(
                      _customEnd == null
                          ? kFixedDate
                          : 'لحد ${dOnly(_customEnd!.toIso8601String())}',
                    ),
                    selected: _customEnd != null,
                    onSelected: (_) => _pickEnd(),
                  ),
                ],
              ),
              HelpText(
                _customEnd == null
                    ? 'الاشتراك بيبدأ دلوقتي وينتهي بعد المدة دي.${p != null && _months >= 12 && numOf(p['annual_discount_percent']) > 0 ? ' فيه خصم سنوي ${numOf(p['annual_discount_percent'])}%.' : ''}'
                    : kFixedEndDateTip,
              ),
              if (p != null &&
                  (p['billing_type'] == 'flat_monthly' ||
                      p['billing_type'] == 'flat_plus_percent'))
                Text(
                  'الرسوم اللي هتتسجل دلوقتي: ${money(_fee())}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              if (p != null &&
                  p['billing_type'] != 'flat_monthly' &&
                  p['billing_type'] != 'flat_plus_percent')
                const HelpText(kPlanNoUpfrontTip),
              const SizedBox(height: 8),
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
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text(kClose),
        ),
        if (c != null && _curLive)
          OutlinedButton(
            onPressed: _busy ? null : () => _go('renew'),
            child: const Text(kRenewCurrent),
          ),
        FilledButton(
          onPressed: _busy ? null : () => _go('change'),
          child: Text(c != null && _curLive ? kChangePlan : kSubscriptionStart),
        ),
      ],
    );
  }
}
