part of 'restaurant_form.dart';

extension on _RestaurantFormState {
  String _badgeAutoFg() {
    final hex = _bColor.text.trim();
    final ok = RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex);
    final base = Color(
      int.parse(
        'FF${(ok ? hex : _RestaurantFormState._defaultBadgeHex).substring(1)}',
        radix: 16,
      ),
    );
    final al = _bOpacity / 100;
    double mix(double c) => c * 255 * al + 255 * (1 - al);
    final lum =
        (mix(base.r) * 299 + mix(base.g) * 587 + mix(base.b) * 114) / 1000;
    return lum > 160 ? '#222222' : '#FFFFFF';
  }

  /// سطر "؟ توضيح" صغير: الشرح الكامل بيفتح في تول تب عند الضغط (قاعدة التول تب)
  Widget _h(String t) => Padding(
    padding: const EdgeInsets.only(top: 3, bottom: 12),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        infoTip(t),
        Text(
          kInfoTitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    ),
  );

  Widget _f(
    String l,
    TextEditingController c,
    String help, {
    bool ltr = false,
    TextInputType? kb,
    int? maxLength,
    String? hint,
    ValueChanged<String>? onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: TextField(
      controller: c,
      keyboardType: kb,
      maxLength: maxLength,
      onChanged: onChanged,
      textDirection: ltr ? TextDirection.ltr : null,
      decoration: InputDecoration(
        label: fieldLabel(l, help),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400),
        counterText: '',
        filled: true,
        fillColor: Colors.white,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Widget _dt(String l, DateTime? v, String help, ValueChanged<DateTime?> set) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: TextField(
          readOnly: true,
          controller: TextEditingController(text: _fmt(v)),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          onTap: () async {
            final n = await _pickDT(v);
            if (n != null) _setState(() => set(n));
          },
          decoration: InputDecoration(
            label: fieldLabel(l, help),
            hintText: kTapToPick,
            filled: true,
            fillColor: Colors.white,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            prefixIcon: v == null
                ? const Icon(Icons.event_outlined)
                : IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: kClear,
                    onPressed: () => _setState(() => set(null)),
                  ),
            border: const OutlineInputBorder(),
          ),
        ),
      );

  /// عنوان فرعي جوه القسم، بيفصل الحاجات اللي ليها علاقة ببعضها جوه نفس الكارت
  Widget _sub(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 15,
          decoration: BoxDecoration(
            color: kBrand,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          t,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );

  Widget _label(String t, String help) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            t,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
        infoTip(help),
      ],
    ),
  );

  Widget _badgePreview() {
    final now = DateTime.now();
    String st;
    Color sc;
    if (!_bOn) {
      st = kBadgeStopped;
      sc = Colors.grey.shade700;
    } else if (_bStart != null && _bStart!.isAfter(now)) {
      st = 'لسه ما بدأتش، هتظهر ${_fmt(_bStart)}';
      sc = Colors.orange.shade800;
    } else if (_bEnd != null && !_bEnd!.isAfter(now)) {
      st = kEndedNotVisible;
      sc = Colors.red.shade800;
    } else {
      st = _bEnd == null ? kActiveNoEnd : 'شغالة دلوقتي وتنتهي ${_fmt(_bEnd)}';
      sc = Colors.green.shade800;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              st,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: sc,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
