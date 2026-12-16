import 'dart:ui' show FontFeature;

import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFFFAFAFA), surface = Color(0xFFFFFFFF);
  static const backgroundDark = Color(0xFF0F172A), surfaceDark = Color(0xFF1E293B);
  static const primary = Color(0xFF0F766E), primaryDark = Color(0xFF2DD4BF);
  static const secondary = Color(0xFFB45309), secondaryDark = Color(0xFFFBBF24);
  static const text = Color(0xFF0F172A), textDark = Color(0xFFF8FAFC);
  static const muted = Color(0xFF475569), mutedDark = Color(0xFFCBD5E1);
  static const border = Color(0xFFE2E8F0), borderDark = Color(0xFF334155);
  /// Input outline: needs 3:1 against the surface, unlike decorative borders.
  static const outline = Color(0xFF64748B);
  static const success = Color(0xFF166534), successDark = Color(0xFF86EFAC);
  static const warning = Color(0xFF92400E), warningDark = Color(0xFFFCD34D);
  static const error = Color(0xFFB91C1C), errorDark = Color(0xFFFCA5A5);
  static const info = Color(0xFF1D4ED8), infoDark = Color(0xFF93C5FD);
}

abstract final class AppTypography {
  static TextTheme textTheme(Color color) {
    TextStyle s(double size, FontWeight weight, [double height = 1.4]) =>
        TextStyle(fontSize: size, fontWeight: weight, height: height, color: color);
    return TextTheme(
      displaySmall: s(36, FontWeight.w700, 1.2), // display
      headlineSmall: s(24, FontWeight.w700, 1.3), // headline
      titleMedium: s(18, FontWeight.w600), // title
      bodyLarge: s(16, FontWeight.w400, 1.5),
      bodyMedium: s(14, FontWeight.w400, 1.5), // body
      labelLarge: s(14, FontWeight.w600), // label
      bodySmall: s(12, FontWeight.w400), // caption
    );
  }

  static TextStyle tabular(TextStyle? base) => (base ?? const TextStyle())
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

abstract final class AppSpacing {
  static const double xs = 4, sm = 8, md = 16, lg = 24, xl = 32, touch = 48;
}

abstract final class AppRadius {
  static const double sm = 8, md = 12, lg = 16, pill = 999;
}

abstract final class AppElevation {
  static const soft = [
    BoxShadow(color: Color(0x0F0F172A), blurRadius: 12, offset: Offset(0, 4)),
  ];
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 200);
  static const shimmer = Duration(milliseconds: 1200);
  static const Curve curve = Curves.easeOutCubic;
}
