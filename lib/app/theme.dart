import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

/// The single app theme (Material 3, Cairo font, brand color).
ThemeData buildTheme() => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kBrand).copyWith(primary: kBrand),
        useMaterial3: true,
        fontFamily: 'Cairo',
        fontFamilyFallback: const ['Noto Sans Arabic', 'Segoe UI', 'Roboto', 'sans-serif'],
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.3),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.35),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.4),
          titleSmall: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.4),
          bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.6),
          bodySmall: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w400, height: 1.5),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.4),
          labelMedium: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.4),
          labelSmall: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.4),
        ),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(48, 44), padding: const EdgeInsets.symmetric(horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
        inputDecorationTheme: InputDecorationTheme(labelStyle: const TextStyle(fontSize: 14), floatingLabelStyle: const TextStyle(fontSize: 13), contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent, insetPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 24)),
        cardTheme: const CardThemeData(color: Colors.white, elevation: 0.5, margin: EdgeInsets.zero),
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
