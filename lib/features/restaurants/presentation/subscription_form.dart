import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class RestaurantSubForm extends StatefulWidget {
  final List<Map<String, dynamic>> plans;
  final Map<String, dynamic> r;
  final Map<String, dynamic>? cur;
  const RestaurantSubForm(this.plans, this.r, this.cur);
  @override
  State<RestaurantSubForm> createState() => _SubFormState();
}

class _SubFormState extends State<RestaurantSubForm> {
  String? _plan;
  late DateTime _start;
  late DateTime _end;
  late String _status;
  late final _note = TextEditingController(text: widget.cur?['payment_note'] as String? ?? '');
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final c = widget.cur;
    _plan = c?['plan_id'] as String? ?? (widget.plans.isNotEmpty ? widget.plans.first['id'] as String : null);
    _start = DateTime.tryParse('${c?['starts_at']}')?.toLocal() ?? DateTime.now();
    _end = DateTime.tryParse('${c?['ends_at']}')?.toLocal() ?? _addMonths(DateTime.now(), 1);
    _status = c?['status'] as String? ?? 'active';
  }

  DateTime _addMonths(DateTime d, int m) {
    final total = d.month - 1 + m;
    final y = d.year + total ~/ 12;
    final mo = total % 12 + 1;
    final lastDay = DateTime(y, mo + 1, 0).day;
    return DateTime(y, mo, d.day > lastDay ? lastDay : d.day, d.hour, d.minute);
  }

  Future<void> _pick(bool start) async {
    final d = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => start ? _start = d : _end = d);
  }

  Future<void> _save({required bool asNew}) async {
    if (_plan == null) {
      toast(context, 'اختار خطة', error: true);
      return;
    }
    if (!_end.isAfter(_start)) {
      toast(context, 'تاريخ النهاية لازم يكون بعد البداية', error: true);
      return;
    }
    final body = {
      'restaurant_id': widget.r['id'],
      'plan_id': _plan,
      'status': _status,
      'starts_at': _start.toUtc().toIso8601String(),
      'ends_at': _end.toUtc().toIso8601String(),
      'payment_note': _note.text.trim().isEmpty ? null : _note.text.trim(),
    };
    setState(() => _busy = true);
    try {
      if (asNew || widget.cur == null) {
        await Api.i.create('subscriptions', body);
      } else {
        body.remove('restaurant_id');
        await Api.i.update('subscriptions', widget.cur!['id'] as String, body);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final durMins = _end.difference(_start).inMinutes;
    final months = (durMins / (30.4 * 1440)).round();
    final durLabel = durMins < 60
        ? '$durMins دقيقة'
        : durMins < 1440
            ? 'حوالي ${(durMins / 60).round()} ساعة'
            : durMins < 30 * 1440
                ? 'حوالي ${(durMins / 1440).ceil()} يوم'
                : 'حوالي $months شهر';
    return AlertDialog(
      title: Text('اشتراك ${widget.r['name']}'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            DropdownButtonFormField<String>(
              initialValue: _plan,
              decoration: const InputDecoration(labelText: 'الخطة', border: OutlineInputBorder()),
              items: [
                for (final p in widget.plans)
                  DropdownMenuItem(value: p['id'] as String, child: Text('${p['name']} - ${money(p['monthly_price'])}/شهر')),
              ],
              onChanged: (v) => setState(() => _plan = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'الحالة', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'active', child: Text('نشط')),
                DropdownMenuItem(value: 'expired', child: Text('منتهي')),
                DropdownMenuItem(value: 'cancelled', child: Text('ملغي')),
              ],
              onChanged: (v) => setState(() => _status = v ?? 'active'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => _pick(true), child: Text('من: ${dOnly(_start.toIso8601String())}'))),
              const SizedBox(width: 8),
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => _pick(false), child: Text('إلى: ${dOnly(_end.toIso8601String())}'))),
            ]),
            const SizedBox(height: 8),
            Text('المدة: $durLabel', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, children: [
              for (final m in [1, 3, 6, 12])
                ActionChip(
                  label: Text(m == 12 ? 'سنة' : '$m شهر'),
                  onPressed: () => setState(() => _end = _addMonths(_start, m)),
                ),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'ملاحظة دفع', border: OutlineInputBorder()),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        if (widget.cur != null)
          OutlinedButton(onPressed: _busy ? null : () => _save(asNew: true), child: const Text('إضافة اشتراك جديد')),
        FilledButton(
            onPressed: _busy ? null : () => _save(asNew: false),
            child: Text(widget.cur != null ? 'حفظ التعديل' : 'حفظ')),
      ],
    );
  }
}


