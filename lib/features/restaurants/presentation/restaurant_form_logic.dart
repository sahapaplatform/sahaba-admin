part of 'restaurant_form.dart';

extension on _FormBodyState {
  String _fmt(DateTime? t) {
    if (t == null) return '';
    String p(int n) => n.toString().padLeft(2, '0');
    return '${t.year}/${p(t.month)}/${p(t.day)}  ${p(t.hour)}:${p(t.minute)}';
  }

  Future<DateTime?> _pickDT(DateTime? cur) async {
    final base = cur ?? DateTime.now();
    final day = await showDatePicker(
        context: context,
        initialDate: base,
        firstDate: DateTime(2024),
        lastDate: DateTime(2100));
    if (day == null || !mounted) return null;
    final tm = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(base));
    if (tm == null) return null;
    return DateTime(day.year, day.month, day.day, tm.hour, tm.minute);
  }

  /// بيجمّع نصوص الحقول ويسلّمها للكوبيت: التحقق والحفظ والـAPI كلهم هناك.
  Future<void> _save() async {
    final c = context.read<RestaurantFormCubit>();
    final res = await c.save(_draft(), existing: widget.r, logoPend: _logoPend, coverPend: _coverPend);
    if (!mounted) return;
    if (!res.ok) {
      toast(context, res.error!, error: true);
      return;
    }
    for (final w in res.warnings) {
      toast(context, w, error: true);
    }
    Navigator.pop(context, true);
  }
}
