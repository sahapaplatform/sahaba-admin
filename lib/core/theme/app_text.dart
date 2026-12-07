import 'package:material_ui/material_ui.dart';

/// ستايلات النص الواحدة للوحة. الثيم (buildTheme) بيبني TextTheme من هنا،
/// والشاشات بتستخدم [AppText] مباشرة بدل ما تكتب TextStyle بالإيد.
abstract final class AppText {
  static const TextStyle pageTitle =
      TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.3);
  static const TextStyle sectionTitle =
      TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.35);
  static const TextStyle cardTitle =
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.4);
  static const TextStyle label =
      TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.4);
  static const TextStyle body =
      TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6);
  static const TextStyle bodySm =
      TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.6);
  static const TextStyle caption =
      TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, height: 1.5);
  static const TextStyle captionBold =
      TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.4);
  static const TextStyle overline =
      TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.4);
  static const TextStyle button =
      TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.4);

  /// الأرقام فى الجداول والتقارير: أرقام بعرض واحد عشان الأعمدة تتراص.
  static const TextStyle number = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
