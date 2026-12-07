part of 'restaurant_form.dart';

extension on _FormBodyState {
  String _badgeAutoFg(RestaurantFormState s) {
    final hex = _bColor.text.trim();
    final ok = RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex);
    final base = Color(int.parse('FF${(ok ? hex : defaultBadgeHex).substring(1)}', radix: 16));
    final al = s.badgeOpacity / 100;
    double mix(double c) => c * 255 * al + 255 * (1 - al);
    final lum = (mix(base.r) * 299 + mix(base.g) * 587 + mix(base.b) * 114) / 1000;
    return lum > 160 ? '#222222' : '#FFFFFF';
  }

  /// سطر "؟ توضيح" صغير: الشرح الكامل بيفتح في تول تب عند الضغط (قاعدة التول تب)
  Widget _h(String t) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.md),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          infoTip(t),
          Text(kInfoTitle, style: TextStyle(fontSize: AppText.sizeXs, color: kInkMuted)),
        ]),
      );

  Widget _f(String l, TextEditingController c, String help,
          {bool ltr = false,
          TextInputType? kb,
          int? maxLength,
          String? hint,
          ValueChanged<String>? onChanged,
          Key? key,
          String? error}) =>
      Padding(
        key: key,
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: TextField(
          controller: c,
          keyboardType: kb,
          maxLength: maxLength,
          onChanged: onChanged,
          textDirection: ltr ? TextDirection.ltr : null,
          decoration: InputDecoration(
              label: fieldLabel(l, help),
              hintText: hint,
              hintStyle: TextStyle(color: kLine),
              errorText: error,
              counterText: '',
              filled: true,
              fillColor: kWhite,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              border: const OutlineInputBorder()),
        ),
      );

  Widget _dt(String l, DateTime? v, String help, ValueChanged<DateTime?> set) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: TextField(
          readOnly: true,
          controller: TextEditingController(text: _fmt(v)),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.right,
          onTap: () async {
            final n = await _pickDT(v);
            if (n != null) set(n);
          },
          decoration: InputDecoration(
              label: fieldLabel(l, help),
              hintText: kTapToPick,
              filled: true,
              fillColor: kWhite,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixIcon: v == null
                  ? const Icon(Icons.event_outlined)
                  : IconButton(icon: const Icon(Icons.close), tooltip: kClear, onPressed: () => set(null)),
              border: const OutlineInputBorder()),
        ),
      );

  /// عنوان فرعي جوه القسم، بيفصل الحاجات اللي ليها علاقة ببعضها جوه نفس الكارت
  Widget _sub(String t) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(children: [
          Container(width: 4, height: 15, decoration: BoxDecoration(color: kBrand, borderRadius: BorderRadius.circular(AppRadius.xxs))),
          const SizedBox(width: AppSpacing.sm),
          Text(t, style: const TextStyle(fontSize: AppText.sizeSm, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _label(String t, String help) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.sizeMd))),
          infoTip(help),
        ]),
      );

  Widget _badgePreview(RestaurantFormState s) {
    final now = DateTime.now();
    String st;
    Color sc;
    if (!s.badgeOn) {
      st = kBadgeStopped;
      sc = kInkSoft;
    } else if (s.badgeStart != null && s.badgeStart!.isAfter(now)) {
      st = 'لسه ما بدأتش، هتظهر ${_fmt(s.badgeStart)}';
      sc = kAmberInk;
    } else if (s.badgeEnd != null && !s.badgeEnd!.isAfter(now)) {
      st = kEndedNotVisible;
      sc = kDangerDeep;
    } else {
      st = s.badgeEnd == null ? kActiveNoEnd : 'شغالة دلوقتي وتنتهي ${_fmt(s.badgeEnd)}';
      sc = kSuccessDeep;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(children: [
        Expanded(child: Text(st, style: TextStyle(fontSize: AppText.sizeSm, height: 1.5, color: sc, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
