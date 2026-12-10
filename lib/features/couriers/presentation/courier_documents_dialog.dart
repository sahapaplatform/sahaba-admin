import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../state/couriers_cubit.dart';
import 'courier_labels.dart';

/// نافذة مستندات المندوب: البطاقة القومي، رخصة القيادة، رخصة/ملكية المركبة.
///
/// قرار أحمد (١٢/١٠ ١:٠٠ ص): المستندات **اختيارية** — بتتسجل وصلاحيتها بتتابع
/// وبيوصل تنبيه قبل الانتهاء بـ١٤ يوم، بس مش شرط للإسناد ومش بتوقف التوزيع.
/// الشاشة دي بتسجّل وبتعرض الحالة بس؛ مفيش أي بلوك هنا ولا في السيرفر.
Future<void> showCourierDocuments(
  BuildContext context,
  Map<String, dynamic> courier, {
  CouriersCubit? cubit,
  DateTime Function()? clock,
}) {
  final c = cubit ?? context.read<CouriersCubit>();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<CouriersCubit>.value(
      value: c,
      child: _DocsDialog(courier, clock: clock),
    ),
  );
}

/// yyyy-mm-dd للتاريخ اللي بيروح للسيرفر.
String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class _DocsDialog extends StatefulWidget {
  final Map<String, dynamic> courier;
  final DateTime Function()? clock;
  const _DocsDialog(this.courier, {this.clock});

  @override
  State<_DocsDialog> createState() => _DocsDialogState();
}

class _DocsDialogState extends State<_DocsDialog> {
  late List<Map<String, dynamic>> _docs = ((widget.courier['documents'] as List?) ?? const [])
      .cast<Map<String, dynamic>>()
      .map((d) => d)
      .toList();

  String? _editing;
  final _number = TextEditingController();
  final _note = TextEditingController();
  final _expiryCtrl = TextEditingController();
  DateTime? _expiry;
  String? _expiryError;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  Map<String, dynamic>? _docOf(String type) {
    for (final d in _docs) {
      if ('${d['type']}' == type) return d;
    }
    return null;
  }

  void _startEdit(String type) {
    final d = _docOf(type);
    setState(() {
      _editing = type;
      _number.text = '${d?['number'] ?? ''}';
      _note.text = '${d?['note'] ?? ''}';
      _expiry = DateTime.tryParse('${d?['expires_on'] ?? ''}');
      _expiryCtrl.text = _expiry == null ? '' : formatDateInput(_expiry!);
      _expiryError = null;
    });
  }

  /// التقويم للاختيار بس. الإدخال اليدوي بقى في خانة التاريخ نفسها، لأن
  /// إدخال التاريخ بتاع Material كان بيعرض يوم/شهر/سنة ويقبل شهر/يوم/سنة.
  void _onExpiryChanged(String v) {
    final t = v.trim();
    if (t.isEmpty) {
      setState(() {
        _expiry = null;
        _expiryError = null;
      });
      return;
    }
    final d = parseDateInput(t);
    final outOfRange =
        d != null && (d.year < _now.year - 10 || d.year > _now.year + 20);
    setState(() {
      _expiry = (d == null || outOfRange) ? null : d;
      _expiryError = d == null
          ? kDocExpiryInvalid
          : (outOfRange ? kDocExpiryOutOfRange : null);
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _expiry ?? _now,
      firstDate: DateTime(_now.year - 10),
      lastDate: DateTime(_now.year + 20),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (d == null || !mounted) return;
    setState(() {
      _expiry = d;
      _expiryCtrl.text = formatDateInput(d);
      _expiryError = null;
    });
  }

  Future<void> _save(String type) async {
    // التاريخ اللي المستخدم كاتبه بنفسه هو المصدر: لو مش مفهوم أو برّه المدى
    // بنوقف ونوريه السبب، بدل ما نحفظ تاريخ تاني.
    final typed = _expiryCtrl.text.trim();
    if (typed.isEmpty) {
      _expiry = null;
    } else {
      final d = parseDateInput(typed);
      final outOfRange =
          d != null && (d.year < _now.year - 10 || d.year > _now.year + 20);
      if (d == null || outOfRange) {
        setState(() => _expiryError =
            d == null ? kDocExpiryInvalid : kDocExpiryOutOfRange);
        return;
      }
      _expiry = d;
    }
    final body = <String, dynamic>{
      'type': type,
      'number': _number.text.trim(),
      'expires_on': _expiry == null ? '' : _ymd(_expiry!),
      'note': _note.text.trim(),
    };
    final res = await context.read<CouriersCubit>().saveDocument(widget.courier, body);
    if (!mounted) return;
    if (res.$2) {
      toast(context, res.$1, error: true);
      return;
    }
    setState(() {
      _docs = [
        ..._docs.where((d) => '${d['type']}' != type),
        {
          'type': type,
          'number': body['number'],
          'expires_on': body['expires_on'] == '' ? null : body['expires_on'],
          'note': body['note'],
        },
      ];
      _editing = null;
    });
    toast(context, res.$1);
  }

  Future<void> _remove(String type) async {
    if (!await confirmDialog(context, kDocDeleteConfirm, ok: kDelete)) return;
    if (!mounted) return;
    final res = await context.read<CouriersCubit>().removeDocument(widget.courier, type);
    if (!mounted) return;
    if (res.$2) {
      toast(context, res.$1, error: true);
      return;
    }
    setState(() {
      _docs = _docs.where((d) => '${d['type']}' != type).toList();
      _editing = null;
    });
    toast(context, res.$1);
  }

  Widget _statusChip(String type) {
    final d = _docOf(type);
    if (d == null) {
      return _pill(kDocNotRecorded, kInkMuted);
    }
    final st = docStatus(d['expires_on'], today: _now);
    if (st == null) return _pill(kDocNoExpiry, kInkMuted);
    return _pill(docStatusLabel(st), docStatusColor(st));
  }

  Widget _pill(String t, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
    decoration: BoxDecoration(
      color: c.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    child: Text(
      t,
      style: TextStyle(fontSize: AppText.sizeXs, fontWeight: FontWeight.w700, color: c),
    ),
  );

  Widget _row(String type) {
    final d = _docOf(type);
    final exp = d?['expires_on'];
    final editing = _editing == type;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  docTypeLabel(type),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppText.sizeMd),
                ),
              ),
              _statusChip(type),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: () => editing ? setState(() => _editing = null) : _startEdit(type),
                child: Text(editing ? kAuditActionCancel : (d == null ? kAdd : kEditData)),
              ),
            ],
          ),
          if (!editing && d != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
              child: Text(
                [
                  if ('${d['number'] ?? ''}'.isNotEmpty) '${d['number']}',
                  if (exp != null) '$kDocExpiryLabel: ${dOnly(exp)}',
                  if ('${d['note'] ?? ''}'.isNotEmpty) '${d['note']}',
                ].join('   •   '),
                style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
              ),
            ),
          if (!editing && d == null)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
              child: Text(
                kCourierDocsOptionalTip,
                style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
              ),
            ),
          if (editing) ...[
            TextField(
              controller: _number,
              decoration: const InputDecoration(labelText: kDocNumberLabel),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _expiryCtrl,
              onChanged: _onExpiryChanged,
              keyboardType: TextInputType.datetime,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: kDocExpiryLabel,
                hintText: kDocExpiryHint,
                errorText: _expiryError,
                suffixIcon: IconButton(
                  onPressed: _pickDate,
                  tooltip: kPickDate,
                  icon: const Icon(Icons.calendar_today, size: 18),
                ),
              ),
            ),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: kNoteOptional),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () => _save(type),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text(kSave),
                ),
                if (d != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
                    child: TextButton.icon(
                      onPressed: () => _remove(type),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text(kDelete),
                    ),
                  ),
              ],
            ),
            const Divider(height: 24),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FormDialog(
    title: '$kCourierDocs — ${widget.courier['name']}',
    width: AppSizes.dialogMd,
    scroll: true,
    cancelLabel: kOk,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.badge_outlined, size: 18, color: kInkSoft),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '$kCourierVehicleType: ${vehicleTypeLabel(widget.courier['vehicle_type'])}',
                style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          kCourierDocsOptionalTip,
          style: TextStyle(fontSize: AppText.sizeXs, color: kInkSoft),
        ),
        const Divider(height: 24),
        for (final t in kCourierDocTypes) _row(t),
      ],
    ),
  );
}
