import 'package:material_ui/material_ui.dart';

/// ستايلات النص الواحدة للوحة. الثيم (buildTheme) بيبني TextTheme من هنا،
/// والشاشات بتستخدم [AppText] مباشرة بدل ما تكتب TextStyle بالإيد.
abstract final class AppText {
  // سلم مقاسات الخط الواحد: كل `fontSize` فى الشاشات بيتاخد من هنا.
  static const double sizeXxs = 11;
  static const double sizeXs = 12;
  static const double sizeSm = 13;
  static const double sizeMd = 14;
  static const double sizeLg = 16;
  static const double sizeXl = 18;
  static const double size2xl = 20;
  static const double size3xl = 24;
  static const double size4xl = 32;

  static const TextStyle pageTitle =
      TextStyle(fontSize: size3xl, fontWeight: FontWeight.w800, height: 1.3);
  static const TextStyle sectionTitle =
      TextStyle(fontSize: size2xl, fontWeight: FontWeight.w800, height: 1.35);
  static const TextStyle cardTitle =
      TextStyle(fontSize: sizeLg, fontWeight: FontWeight.w700, height: 1.4);
  static const TextStyle label =
      TextStyle(fontSize: sizeMd, fontWeight: FontWeight.w700, height: 1.4);
  static const TextStyle body =
      TextStyle(fontSize: sizeLg, fontWeight: FontWeight.w400, height: 1.6);
  static const TextStyle bodySm =
      TextStyle(fontSize: sizeMd, fontWeight: FontWeight.w400, height: 1.6);
  static const TextStyle caption =
      TextStyle(fontSize: sizeXs, fontWeight: FontWeight.w400, height: 1.5);
  static const TextStyle captionBold =
      TextStyle(fontSize: sizeXs, fontWeight: FontWeight.w600, height: 1.4);
  static const TextStyle overline =
      TextStyle(fontSize: sizeXxs, fontWeight: FontWeight.w600, height: 1.4);
  static const TextStyle button =
      TextStyle(fontSize: sizeMd, fontWeight: FontWeight.w700, height: 1.4);

  /// الأرقام فى الجداول والتقارير: أرقام بعرض واحد عشان الأعمدة تتراص.
  static const TextStyle number = TextStyle(
    fontSize: sizeMd,
    fontWeight: FontWeight.w600,
    height: 1.4,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
