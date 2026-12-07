import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../plans/presentation/billing_labels.dart';
import '../domain/merchant_money.dart';
import '../domain/merchant_money_repo.dart';

/// دفتر حركة الفلوس بين التاجر والمنصة: زرارين اتجاه، ترحيل شهر، وقايمة حركات.
///
/// الدفتر **مش بيتعدّل ومبيتمسحش**: مفيش زرار تعديل ولا حذف على أي حركة،
/// والتصحيح بيبقى حركة جديدة في الاتجاه المعاكس.
class MerchantMoneySection extends StatefulWidget {
  const MerchantMoneySection({
    super.key,
    required this.restaurantId,
    this.repo = const ApiMerchantMoneyRepo(),
  });

  final String restaurantId;
  final MerchantMoneyRepo repo;

  @override
  State<MerchantMoneySection> createState() => _MerchantMoneySectionState();
}

class _MerchantMoneySectionState extends State<MerchantMoneySection> {
  late Future<MerchantMoneyPage> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repo.load(widget.restaurantId);
  }

  void _reload() {
    setState(() {
      _future = widget.repo.load(widget.restaurantId);
    });
  }

  Future<void> _openPayment(String direction) async {
    final ok = await showDialog<String>(
      context: context,
      builder: (c) => _PaymentDialog(
        direction: direction,
        onSave: (body) => widget.repo.recordPayment(
          restaurantId: widget.restaurantId,
          direction: direction,
          amount: body.amount,
          method: body.method,
          reference: body.reference,
          paidAt: body.paidAt,
          note: body.note,
        ),
      ),
    );
    if (ok != null && mounted) {
      toast(context, kMoneySaved);
      _reload();
    }
  }

  Future<void> _openCarry() async {
    final ok = await showDialog<String>(
      context: context,
      builder: (c) => _CarryDialog(
        onSave: (body) => widget.repo.recordCarry(
          restaurantId: widget.restaurantId,
          amount: body.amount,
          periodMonth: body.period,
          note: body.note,
        ),
      ),
    );
    if (ok != null && mounted) {
      toast(context, kMoneyCarrySaved);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MerchantMoneyPage>(
      future: _future,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return const SizedBox(height: 100, child: AppSpinner.page());
        }
        if (s.hasError) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle(kMoneySectionTitle, kMoneySectionTip),
            Text(errText(s.error!)),
            TextButton(onPressed: _reload, child: const Text(kRetry)),
          ]);
        }
        final p = s.data!;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionTitle(kMoneySectionTitle, kMoneySectionTip),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
            FilledButton.icon(
              onPressed: () => _openPayment(kMoneyDirMerchantToSahaba),
              icon: const Icon(AppIcons.back, size: 18),
              label: const Text(kMoneyDirToSahabaLabel),
            ),
            FilledButton.icon(
              onPressed: () => _openPayment(kMoneyDirSahabaToMerchant),
              icon: const Icon(AppIcons.forward, size: 18),
              label: const Text(kMoneyDirToMerchantLabel),
            ),
            OutlinedButton.icon(
              onPressed: _openCarry,
              icon: const Icon(AppIcons.forward, size: 18),
              label: const Text(kMoneyCarryButton),
            ),
          ]),
          const SizedBox(height: AppSpacing.md),
          _total(kMoneyTotalToSahaba, p.toSahaba),
          _total(kMoneyTotalToMerchant, p.toMerchant),
          const SizedBox(height: AppSpacing.xs),
          Text(kMoneyNoEditNote,
              style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
          const SizedBox(height: AppSpacing.sm),
          if (p.movements.isEmpty)
            const Text(kMoneyEmpty)
          else
            for (final m in p.movements) _movementRow(m),
        ]);
      },
    );
  }

  Widget _total(String label, num v) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(money(v), style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      );

  Widget _movementRow(MerchantMovement m) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(
                '${moneyDirectionArrow(m.direction)} ${moneyDirectionLabel(m.direction)}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: AppText.sizeSm),
              ),
            ),
            Text(money(m.amount), style: const TextStyle(fontWeight: FontWeight.bold)),
          ]),
          Text(
            '${moneyMethods[m.method] ?? m.method} · ${m.reference} · ${dt(m.paidAt)}',
            style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
          ),
          if (m.note.isNotEmpty)
            Text(m.note, style: const TextStyle(fontSize: AppText.sizeXs, color: kInkSoft)),
        ]),
      );
}

typedef _PaymentBody = ({num amount, String method, String reference, String? paidAt, String? note});
typedef _CarryBody = ({num amount, String period, String? note});

/// فورم السداد: الاتجاه ثابت جاي من الزرار ومكتوب في العنوان — مش خانة.
class _PaymentDialog extends StatefulWidget {
  const _PaymentDialog({required this.direction, required this.onSave});
  final String direction;
  final Future<String> Function(_PaymentBody body) onSave;

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();
  String _method = 'bank_transfer';
  late final _paidAtCtl = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
  Map<String, String> _errs = const {};
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _note.dispose();
    _paidAtCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final errs = validatePaymentDraft(
        amount: _amount.text, reference: _reference.text, paidAt: _paidAtCtl.text);
    if (errs.isNotEmpty) {
      setState(() => _errs = errs);
      return;
    }
    setState(() {
      _errs = const {};
      _busy = true;
    });
    try {
      final id = await widget.onSave((
        amount: num.parse(_amount.text.trim()),
        method: _method,
        reference: _reference.text.trim(),
        paidAt: _paidAtCtl.text.trim(),
        note: _note.text,
      ));
      if (mounted) Navigator.pop(context, id);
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
  Widget build(BuildContext context) {
    final dir = moneyDirectionLabel(widget.direction);
    return AlertDialog(
      title: Text('${moneyDirectionArrow(widget.direction)} $dir'),
      content: SizedBox(
        width: AppSizes.dialog,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: kMoneyAmountLabel,
                errorText: _errs['amount'],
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
              controller: _paidAtCtl,
              decoration: InputDecoration(
                labelText: kMoneyDateLabel,
                errorText: _errs['paidAt'],
              ),
            ),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: kMoneyNoteLabel),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text(kAuditActionCancel)),
        FilledButton(onPressed: _busy ? null : _save, child: const Text(kSave)),
      ],
    );
  }
}

class _CarryDialog extends StatefulWidget {
  const _CarryDialog({required this.onSave});
  final Future<String> Function(_CarryBody body) onSave;

  @override
  State<_CarryDialog> createState() => _CarryDialogState();
}

class _CarryDialogState extends State<_CarryDialog> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late final _periodCtl = TextEditingController(text: _nextMonth());
  Map<String, String> _errs = const {};
  bool _busy = false;

  static String _nextMonth() {
    final n = DateTime.now();
    final m = DateTime(n.year, n.month + 1, 1);
    return '${m.year}-${'${m.month}'.padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _periodCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final errs = validateCarryDraft(amount: _amount.text, period: _periodCtl.text);
    if (errs.isNotEmpty) {
      setState(() => _errs = errs);
      return;
    }
    setState(() {
      _errs = const {};
      _busy = true;
    });
    try {
      final id = await widget.onSave((
        amount: num.parse(_amount.text.trim()),
        period: _periodCtl.text.trim(),
        note: _note.text,
      ));
      if (mounted) Navigator.pop(context, id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, moneyErrText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text(kMoneyCarryTitle),
        content: SizedBox(
          width: AppSizes.dialog,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: kMoneyAmountLabel,
                errorText: _errs['amount'],
              ),
            ),
            TextField(
              controller: _periodCtl,
              decoration: InputDecoration(
                labelText: kMoneyPeriodLabel,
                errorText: _errs['period'],
              ),
            ),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: kMoneyNoteLabel),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text(kAuditActionCancel)),
          FilledButton(onPressed: _busy ? null : _save, child: const Text(kSave)),
        ],
      );
}
