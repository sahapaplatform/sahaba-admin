import 'package:material_ui/material_ui.dart';
import '../../../core/network/api.dart';
import '../../../core/core.dart';

class RestaurantHoursForm extends StatefulWidget {
  final Map<String, dynamic> r;
  final List<Map<String, dynamic>> hours;
  const RestaurantHoursForm(this.r, this.hours);
  @override
  State<RestaurantHoursForm> createState() => _HoursFormState();
}

class _HoursFormState extends State<RestaurantHoursForm> {
  static const _names = ['الأحد', 'الاتنين', 'التلات', 'الأربع', 'الخميس', 'الجمعة', 'السبت'];
  // Database days: 0 = Sunday ... 6 = Saturday.
  late final List<bool> _closed;
  late final List<TimeOfDay> _open;
  late final List<TimeOfDay> _close;
  bool _always = false;
  bool _busy = false;

  static TimeOfDay _parse(dynamic v, TimeOfDay d) {
    final p = '${v ?? ''}'.split(':');
    if (p.length < 2) return d;
    return TimeOfDay(hour: int.tryParse(p[0]) ?? d.hour, minute: int.tryParse(p[1]) ?? d.minute);
  }

  @override
  void initState() {
    super.initState();
    _always = widget.hours.isEmpty;
    _closed = List.filled(7, false);
    _open = List.filled(7, const TimeOfDay(hour: 10, minute: 0));
    _close = List.filled(7, const TimeOfDay(hour: 23, minute: 59));
    for (final h in widget.hours) {
      final d = h['day_of_week'] as int;
      _closed[d] = h['is_closed'] == true;
      _open[d] = _parse(h['opens_at'], _open[d]);
      _close[d] = _parse(h['closes_at'], _close[d]);
    }
  }

  String _fmt(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime(int d, bool open) async {
    final t = await showTimePicker(context: context, initialTime: open ? _open[d] : _close[d]);
    if (t == null) return;
    setState(() => open ? _open[d] = t : _close[d] = t);
  }

  void _copyFirst() {
    setState(() {
      for (var i = 0; i < 7; i++) {
        _closed[i] = _closed[0];
        _open[i] = _open[0];
        _close[i] = _close[0];
      }
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final rows = [
        for (var d = 0; d < 7; d++)
          {
            'day_of_week': d,
            'is_closed': _always ? false : _closed[d],
            'opens_at': _always ? '00:00' : (_closed[d] ? null : _fmt(_open[d])),
            'closes_at': _always ? '23:59' : (_closed[d] ? null : _fmt(_close[d])),
          }
      ];
      await Api.i.putHours(widget.r['id'] as String, rows);
      if (mounted) {
        toast(context, 'اتحفظت ساعات العمل');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        toast(context, errText(e), error: true);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('ساعات عمل ${widget.r['name']}'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('شغال 24 ساعة كل يوم'),
              value: _always,
              onChanged: (v) => setState(() => _always = v),
            ),
            if (!_always) ...[
              const Align(
                  alignment: Alignment.centerRight,
                  child: Text('لو الإغلاق بعد منتصف الليل (مثلا من 18:00 لـ 02:00) اكتبه عادي.',
                      style: TextStyle(fontSize: 12, color: Colors.grey))),
              for (var d = 0; d < 7; d++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    SizedBox(width: 60, child: Text(_names[d], style: const TextStyle(fontWeight: FontWeight.w600))),
                    Switch(value: !_closed[d], onChanged: (v) => setState(() => _closed[d] = !v)),
                    if (_closed[d])
                      const Expanded(child: Text('إجازة', style: TextStyle(color: Colors.grey)))
                    else ...[
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () => _pickTime(d, true), child: Text('من ${_fmt(_open[d])}'))),
                      const SizedBox(width: 6),
                      Expanded(
                          child: OutlinedButton(
                              onPressed: () => _pickTime(d, false), child: Text('إلى ${_fmt(_close[d])}'))),
                    ],
                  ]),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: _copyFirst, child: const Text('انسخ إعدادات الأحد على كل الأيام')),
              ),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('حفظ')),
      ],
    );
  }
}
