import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../core/theme/app_spacing.dart';

/// The single app theme (Material 3, Cairo font, brand color).
ThemeData buildTheme() => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kBrand).copyWith(primary: kBrand),
        useMaterial3: true,
        fontFamily: 'Cairo',
        fontFamilyFallback: const ['Noto Sans Arabic', 'Segoe UI', 'Roboto', 'sans-serif'],
        // كل ستايلات النص من AppText — مصدر واحد للثيم وللشاشات.
        textTheme: const TextTheme(
          headlineSmall: AppText.pageTitle,
          titleLarge: AppText.sectionTitle,
          titleMedium: AppText.cardTitle,
          titleSmall: AppText.label,
          bodyLarge: AppText.body,
          bodyMedium: AppText.bodySm,
          bodySmall: AppText.caption,
          labelLarge: AppText.button,
          labelMedium: AppText.captionBold,
          labelSmall: AppText.overline,
        ),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)))),
        inputDecorationTheme: InputDecorationTheme(labelStyle: const TextStyle(fontSize: AppText.sizeMd), floatingLabelStyle: const TextStyle(fontSize: AppText.sizeSm), contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg), border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md))),
        scaffoldBackgroundColor: kScaffold,
        dialogTheme: const DialogThemeData(backgroundColor: kWhite, surfaceTintColor: Colors.transparent, insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xl)),
        cardTheme: const CardThemeData(color: kWhite, elevation: 0.5, margin: EdgeInsets.zero),
      );

/// Scrolling for the whole app. A mouse drag scrolls and pulls to refresh the
/// same way a finger does on a phone, and every list stays scrollable even when
/// it is shorter than the screen, so the pull gesture always has something to
/// pull.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();
  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.unknown,
      };
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics());
}
