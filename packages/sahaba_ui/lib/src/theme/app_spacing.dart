import 'package:material_ui/material_ui.dart';

/// مقياس المسافات الواحد للوحة كلها (4 / 8 / 12 / 16 / 24 / 32 / 48).
///
/// كل مسافة أو حشو فى الشاشات بيتاخد من هنا، مش رقم مكتوب بالإيد، عشان
/// المسافات تبقى متساوية على كل الشاشات وتتظبط من مكان واحد.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;

  // مسافات جاهزة بدل `SizedBox(height: 8)` المتكرر.
  static const Widget gapXs = SizedBox(height: xs);
  static const Widget gapSm = SizedBox(height: sm);
  static const Widget gapMd = SizedBox(height: md);
  static const Widget gapLg = SizedBox(height: lg);
  static const Widget gapXl = SizedBox(height: xl);

  // مسافات أفقية جوه صف واحد.
  static const Widget hGapXs = SizedBox(width: xs);
  static const Widget hGapSm = SizedBox(width: sm);
  static const Widget hGapMd = SizedBox(width: md);
  static const Widget hGapLg = SizedBox(width: lg);
}

/// أنصاف الأقطار (الزوايا) — الشارات والكروت والحقول كلها من نفس السلم.
abstract final class AppRadius {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius rXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius rSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius rMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius rLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius rPill = BorderRadius.all(Radius.circular(pill));
}

/// حدود وعرض المحتوى.
abstract final class AppSizes {
  /// أقصى عرض لعمود المحتوى على الشاشات الكبيرة — السطور الطويلة صعبة القراءة.
  static const double contentMax = 1280;

  /// عرض الفورمز والدايلوجات.
  static const double formMax = 440;

  /// أقل عرض لعمود فى الشبكة المتجاوبة.
  static const double cardMin = 260;

  /// ارتفاع عناصر التحكم (زرار/حقل) — نفس المقاس فى كل الشاشات.
  static const double control = 44;

  // مقاسات عناصر ثابتة متكررة (سبينر صغير، صورة مصغّرة).
  static const double spinnerSm = 16;
  static const double spinnerMd = 18;
  static const double thumbSm = 44;
  static const double thumb = 72;
  static const double field = 52;

  // مقاسات مساحات وعناصر كبيرة (مش مسافات): أعمدة جداول، مخططات، خرائط، نوافذ.
  static const double colSm = 110;
  static const double chartSm = 120;
  static const double chart = 130;
  static const double col = 150;
  static const double colMd = 190;
  static const double media = 200;
  static const double mapSm = 250;
  static const double picker = 260;
  static const double map = 300;
  static const double panel = 320;
  static const double panelLg = 380;
  static const double square = 420;
  static const double dialogSm = 400;
  static const double dialog = 440;
  static const double dialogMd = 460;
  static const double dialogLg = 520;
  static const double dialogXl = 560;
  static const double canvas = 640;
}
