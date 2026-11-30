import 'package:material_ui/material_ui.dart';

/// Shared controls for every admin-styled chip/badge (branch chip, discount badge, ...):
/// optional custom text (AR/EN), background color + opacity, text color, optional font
/// weight, and a live preview. Colors are kept as '#RRGGBB' in the controllers; an empty
/// field means the stylesheet default.
///
/// Validate with [colorError], and build the values to save with [finalBg] (merges the
/// opacity into '#RRGGBBAA') and [finalFg]. [baseHex] and [opacityOf] split a saved
/// '#RRGGBBAA' back into the field and the slider.
class BadgeStyleControls extends StatelessWidget {
  final TextEditingController? textAr;
  final String textArLabel;
  final String? textArHelp;
  final String? textArHint;
  final TextEditingController? textEn;
  final String textEnLabel;
  final String? textEnHelp;
  final int textMaxLength;
  final TextEditingController bgColor;
  final double bgOpacity;
  final ValueChanged<double> onBgOpacity;
  final TextEditingController textColor;
  final int? fontWeight;
  final ValueChanged<int>? onFontWeight;
  final String defaultBgHex;
  final String defaultFgHex;
  final String previewText;
  final VoidCallback onChanged;
  final List<String> bgPresets;
  final List<String> fgPresets;

  const BadgeStyleControls({
    super.key,
    this.textAr,
    this.textArLabel = 'النص بالعربي',
    this.textArHelp,
    this.textArHint,
    this.textEn,
    this.textEnLabel = 'النص بالإنجليزي',
    this.textEnHelp,
    this.textMaxLength = 60,
    required this.bgColor,
    required this.bgOpacity,
    required this.onBgOpacity,
    required this.textColor,
    required this.previewText,
    required this.onChanged,
    this.fontWeight,
    this.onFontWeight,
    this.defaultBgHex = '#F0F1F0',
    this.defaultFgHex = '#121514',
    this.bgPresets = const ['#F0F1F0', '#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#8E24AA', '#212121'],
    this.fgPresets = const ['#121514', '#FFFFFF', '#E53935', '#FB8C00', '#43A047', '#1E88E5', '#8E24AA', '#6D4C41'],
  });

  static final _hexRe = RegExp(r'^#[0-9a-fA-F]{6}$');

  /// null when the field is empty (default) or a valid '#RRGGBB'; otherwise the Arabic error.
  static String? colorError(String hex, String what) =>
      hex.trim().isEmpty || _hexRe.hasMatch(hex.trim()) ? null : '$what: اكتب كود زي #1E88E5 أو اختار من الألوان';

  /// The background value to save: '#RRGGBB' (or the default) plus the opacity as alpha when under 100%.
  static String? finalBg(String hex, double opacity, String defaultBgHex) {
    final h = hex.trim();
    if (opacity < 100) {
      return (h.isEmpty ? defaultBgHex : h.toUpperCase()) +
          (opacity / 100 * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
    }
    return h.isEmpty ? null : h;
  }

  /// The text color value to save: null keeps the stylesheet default.
  static String? finalFg(String hex) => hex.trim().isEmpty ? null : hex.trim();

  static String baseHex(String? v) => (v != null && v.length >= 7) ? v.substring(0, 7) : (v ?? '');
  static double opacityOf(String? v) {
    if (v == null || v.length != 9) return 100;
    final a = int.tryParse(v.substring(7, 9), radix: 16);
    return a == null ? 100 : (a / 255 * 100).roundToDouble();
  }

  static Color _color(String h, Color d) =>
      _hexRe.hasMatch(h.trim()) ? Color(int.parse('FF${h.trim().substring(1)}', radix: 16)) : d;

  Widget _label(String t, String help) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 2),
          Text(help, style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.grey.shade700)),
        ]),
      );

  Widget _swatches(TextEditingController c, List<String> colors) => Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final col in colors)
            InkWell(
              onTap: () {
                c.text = col;
                onChanged();
              },
              borderRadius: BorderRadius.circular(99),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    color: Color(int.parse('FF${col.substring(1)}', radix: 16)),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: c.text.toUpperCase() == col ? Colors.black : Colors.black12,
                        width: c.text.toUpperCase() == col ? 3 : 1)),
              ),
            ),
          SizedBox(
              width: 150,
              child: TextField(
                  controller: c,
                  onChanged: (_) => onChanged(),
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                      labelText: 'الكود', hintText: '#RRGGBB', filled: true, fillColor: Colors.white, border: OutlineInputBorder()))),
          TextButton(
              onPressed: () {
                c.text = '';
                onChanged();
              },
              child: const Text('الافتراضي')),
        ],
      );

  Widget _textField(TextEditingController c, String label, String? help, String? hint, bool ltr) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: TextField(
          controller: c,
          maxLength: textMaxLength,
          onChanged: (_) => onChanged(),
          textDirection: ltr ? TextDirection.ltr : null,
          decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400),
              helperText: help,
              helperMaxLines: 3,
              counterText: '',
              filled: true,
              fillColor: Colors.white,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final bg = _color(bgColor.text, Color(int.parse('FF${defaultBgHex.substring(1)}', radix: 16)))
        .withValues(alpha: bgOpacity / 100);
    final fg = _color(textColor.text, Color(int.parse('FF${defaultFgHex.substring(1)}', radix: 16)));
    final fw = FontWeight.values.firstWhere((w) => w.value == (fontWeight ?? 800), orElse: () => FontWeight.w800);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          if (previewText.trim().isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.black26), borderRadius: BorderRadius.circular(9)),
              child: Text('مفيش نص - مش هتظهر',
                  style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600, fontSize: 12.5)),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
              child: Text(previewText, style: TextStyle(color: fg, fontWeight: fw, fontSize: 13.5)),
            ),
          const SizedBox(width: 10),
          Expanded(
              child: Text('معاينة مباشرة زي ما هتظهر للعميل',
                  style: TextStyle(fontSize: 13, height: 1.5, color: Colors.grey.shade700, fontWeight: FontWeight.w600))),
        ]),
      ),
      if (textAr != null) _textField(textAr!, textArLabel, textArHelp, textArHint, false),
      if (textEn != null) _textField(textEn!, textEnLabel, textEnHelp, null, true),
      if (onFontWeight != null) ...[
        _label('سمك الخط', 'اختار سمك خط النص جوه الخانة. الافتراضي 800 زي الشكل الحالي.'),
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: DropdownButtonFormField<int>(
            initialValue: fontWeight ?? 800,
            decoration: const InputDecoration(
                labelText: 'سمك الخط', filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 400, child: Text('عادي (400)')),
              DropdownMenuItem(value: 500, child: Text('متوسط (500)')),
              DropdownMenuItem(value: 600, child: Text('نص تخين (600)')),
              DropdownMenuItem(value: 700, child: Text('تخين (700)')),
              DropdownMenuItem(value: 800, child: Text('تخين قوي (800) — الافتراضي')),
              DropdownMenuItem(value: 900, child: Text('أتخن حاجة (900)')),
            ],
            onChanged: (v) => onFontWeight!(v ?? 800),
          ),
        ),
      ],
      _label('لون النص', 'اختار لون جاهز أو اكتب الكود بنفسك. فاضي = اللون الافتراضي.'),
      Padding(padding: const EdgeInsets.only(bottom: 18), child: _swatches(textColor, fgPresets)),
      _label('لون الخلفية', 'اختار لون جاهز أو اكتب الكود بنفسك. فاضي = اللون الافتراضي.'),
      Padding(padding: const EdgeInsets.only(bottom: 18), child: _swatches(bgColor, bgPresets)),
      _label('شفافية الخلفية', 'حرّك الشريط: 100% لون كامل، وكل ما تقلل الرقم الخلفية بتبقى أشفاف. الشفافية على الخلفية بس، النص بيفضل واضح.'),
      Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(children: [
          Expanded(
            child: Slider(
              value: bgOpacity,
              min: 0,
              max: 100,
              divisions: 20,
              label: '${bgOpacity.round()}%',
              onChanged: onBgOpacity,
            ),
          ),
          SizedBox(
              width: 52,
              child: Text('${bgOpacity.round()}%', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      ),
    ]);
  }
}
