import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// مقاسات الشاشة اللى اللوحة بتتعامل معاها.
enum ScreenSize { mobile, tablet, desktop }

/// نقاط الانكسار الواحدة للتطبيق كله.
///
/// موبايل: أقل من 700 — تابلت: 700 لحد 1100 — ديسكتوب: 1100 وطالع.
/// الأرقام دى هى المصدر الوحيد؛ ممنوع أى شاشة تقارن `width` برقم مكتوب بالإيد.
abstract final class AppBreakpoints {
  static const double tablet = 700;
  static const double desktop = 1100;
}

extension ResponsiveContext on BuildContext {
  Size get mediaSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  ScreenSize get screen => switch (screenWidth) {
        < AppBreakpoints.tablet => ScreenSize.mobile,
        < AppBreakpoints.desktop => ScreenSize.tablet,
        _ => ScreenSize.desktop,
      };

  bool get isMobile => screen == ScreenSize.mobile;
  bool get isTablet => screen == ScreenSize.tablet;
  bool get isDesktop => screen == ScreenSize.desktop;

  /// قيمة حسب المقاس: الموبايل والتابلت بياخدوا [mobile] افتراضياً.
  T responsive<T>({required T mobile, T? tablet, T? desktop}) => switch (screen) {
        ScreenSize.mobile => mobile,
        ScreenSize.tablet => tablet ?? mobile,
        ScreenSize.desktop => desktop ?? tablet ?? mobile,
      };

  /// حشو الصفحة: ضيق على الموبايل وواسع على الديسكتوب، والقيمة من مقياس المسافات.
  EdgeInsets get pagePadding => EdgeInsets.fromLTRB(
        responsive(mobile: AppSpacing.md, tablet: AppSpacing.lg, desktop: AppSpacing.xl),
        responsive(mobile: AppSpacing.sm, tablet: AppSpacing.md, desktop: AppSpacing.lg),
        responsive(mobile: AppSpacing.md, tablet: AppSpacing.lg, desktop: AppSpacing.xl),
        AppSpacing.xl,
      );
}

/// عمود محتوى بعرض أقصى، فالسطور والجداول مابتفردش على شاشة عريضة.
class ContentColumn extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final bool center;
  const ContentColumn({super.key, required this.child, this.maxWidth = AppSizes.contentMax, this.center = true});

  @override
  Widget build(BuildContext context) => Align(
        alignment: center ? Alignment.topCenter : Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

/// شبكة متجاوبة: بتحسب عدد الأعمدة من عرض المساحة المتاحة، مش من نوع الجهاز،
/// فبتشتغل صح جوه عمود ضيق أو دايلوج برضه.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double minItemWidth;
  final double spacing;
  final double runSpacing;

  /// أقصى عدد أعمدة حتى على أوسع شاشة.
  final int maxColumns;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = AppSizes.cardMin,
    this.spacing = AppSpacing.md,
    this.runSpacing = AppSpacing.md,
    this.maxColumns = 4,
  });

  /// عدد أعمدة متوازن: بيفضّل صفوف كاملة على صف أخير فيه عنصر واحد أو اتنين
  /// (٤ كروت على ٣ أعمدة = ٣ + ١ بايخة، فبتنزل لـ٢ = ٢ + ٢).
  static int _balancedColumns(int count, int fits) {
    if (count <= 1 || fits <= 1) return fits;
    for (var c = fits; c >= 2; c--) {
      final rest = count % c;
      if (rest == 0 || rest * 2 >= c) return c;
    }
    return fits;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final available = c.maxWidth.isFinite ? c.maxWidth : MediaQuery.sizeOf(context).width;
          final fits = ((available + spacing) / (minItemWidth + spacing)).floor().clamp(1, maxColumns);
          final columns = _balancedColumns(children.length, fits);
          final width = (available - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            children: [
              for (final child in children) SizedBox(width: width, child: child),
            ],
          );
        },
      );
}

/// صف بيتحول لعمود على الموبايل. مفيد لأى «عنوان + إجراءات» أو «حقلين جانب بعض».
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;
  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing = AppSpacing.sm,
  });

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(width: spacing, height: spacing);
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(gap);
      items.add(Flexible(child: children[i]));
    }
    if (context.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            children[i],
          ],
        ],
      );
    }
    return Row(mainAxisAlignment: mainAxisAlignment, crossAxisAlignment: crossAxisAlignment, children: items);
  }
}
