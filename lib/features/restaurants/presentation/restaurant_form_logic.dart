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
  /// عنوان القسم اللي فيه كل حقل، عشان نفتحه لو كان مقفول والحقل طلع ناقص.
  static const _sectionOf = <String, String>{
    'name': kBasicsSection,
    'gov': kStoreLocation,
    'storeType': kTaxonomySection,
  };

  Future<void> _save() async {
    final c = context.read<RestaurantFormCubit>();
    _fieldErrors.clear();
    final res = await c.save(_draft(), existing: widget.r, logoPend: _logoPend, coverPend: _coverPend);
    if (!mounted) return;
    if (!res.ok) {
      // الحقول الناقصة بتتعلّم نفسها (إطار + رسالة تحتها)، والقسم بيتفتح لو كان مقفول،
      // والشاشة بتروح على أول حقل. الرسالة العامة بتفضل للحاجات اللي ملهاش حقل.
      _fieldErrors.addAll(res.fields);
      if (_fieldErrors.isNotEmpty) {
        _fieldErrors.keys.map((f) => _sectionOf[f]).whereType<String>().forEach(c.openSection);
        _bump();
        // بعد ما الأقسام تتفتح والحقول تترسم، نروح على أول حقل ناقص.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final ctx = _keyOf(_fieldErrors.keys.first)?.currentContext;
          if (ctx != null) {
            Scrollable.ensureVisible(ctx,
                duration: const Duration(milliseconds: 250), alignment: 0.1);
          }
        });
      }
      toast(context, res.error!, error: true);
      return;
    }
    for (final w in res.warnings) {
      toast(context, w, error: true);
    }
    Navigator.pop(context, true);
  }
}
