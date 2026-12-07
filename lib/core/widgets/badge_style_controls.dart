import 'package:material_ui/material_ui.dart';
import 'common_widgets.dart';
import 'forms.dart';
import '../constants/app_strings.dart';
import '../theme/app_text.dart';
import '../theme/app_spacing.dart';
import '../theme/app_colors.dart';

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
    this.textArLabel = kBadgeTextArWidgets,
    this.textArHelp,
    this.textArHint,
    this.textEn,
    this.textEnLabel = kBadgeTextEnWidgets,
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
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppText.sizeMd))),
          infoTip(help),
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
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    color: Color(int.parse('FF${col.substring(1)}', radix: 16)),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: c.text.toUpperCase() == col ? kInk : kScrim12,
                        width: c.text.toUpperCase() == col ? 3 : 1)),
              ),
            ),
          SizedBox(
              width: AppSizes.col,
              child: TextField(
                  controller: c,
                  onChanged: (_) => onChanged(),
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                      labelText: kCode, hintText: '#RRGGBB', filled: true, fillColor: kWhite, border: OutlineInputBorder()))),
          TextButton(
              onPressed: () {
                c.text = '';
                onChanged();
              },
              child: const Text(kDefault)),
        ],
      );

  Widget _textField(TextEditingController c, String label, String? help, String? hint, bool ltr) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: TextField(
          controller: c,
          maxLength: textMaxLength,
          onChanged: (_) => onChanged(),
          textDirection: ltr ? TextDirection.ltr : null,
          decoration: InputDecoration(
              label: help == null ? null : fieldLabel(label, help),
              labelText: help == null ? label : null,
              hintText: hint,
              hintStyle: TextStyle(color: kLine),
              counterText: '',
              filled: true,
              fillColor: kWhite,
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
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Row(children: [
          if (previewText.trim().isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                  border: Border.all(color: kScrim26), borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Text(kBadgeNoTextHidden,
                  style: TextStyle(color: kInkSoft, fontWeight: FontWeight.w600, fontSize: AppText.sizeXs)),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Text(previewText, style: TextStyle(color: fg, fontWeight: fw, fontSize: AppText.sizeSm)),
            ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
              child: Text(kBadgeLivePreview,
                  style: TextStyle(fontSize: AppText.sizeSm, height: 1.5, color: kInkSoft, fontWeight: FontWeight.w600))),
        ]),
      ),
      if (textAr != null) _textField(textAr!, textArLabel, textArHelp, textArHint, false),
      if (textEn != null) _textField(textEn!, textEnLabel, textEnHelp, null, true),
      if (onFontWeight != null) ...[
        _label(kFontWeightLabel, kFontWeightHint),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: DropdownButtonFormField<int>(
            initialValue: fontWeight ?? 800,
            decoration: const InputDecoration(
                labelText: kFontWeightLabel, filled: true, fillColor: kWhite, border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 400, child: Text(kWeight400)),
              DropdownMenuItem(value: 500, child: Text(kWeight500)),
              DropdownMenuItem(value: 600, child: Text(kWeight600)),
              DropdownMenuItem(value: 700, child: Text(kWeight700)),
              DropdownMenuItem(value: 800, child: Text(kWeight800Default)),
              DropdownMenuItem(value: 900, child: Text(kWeight900)),
            ],
            onChanged: (v) => onFontWeight!(v ?? 800),
          ),
        ),
      ],
      _label(kTextColor, kColorHint),
      Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: _swatches(textColor, fgPresets)),
      _label(kBackgroundColor, kColorHint),
      Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: _swatches(bgColor, bgPresets)),
      _label(kBackgroundOpacity, kOpacityHint),
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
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
              width: AppSizes.field,
              child: Text('${bgOpacity.round()}%', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      ),
    ]);
  }
}
