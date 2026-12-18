

import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFFFFFFFF), surface = Color(0xFFFFFFFF);
  static const backgroundDark = Color(0xFF08132B), surfaceDark = Color(0xFF111F3D);
  static const primary = Color(0xFF0B1F3A), primaryDark = Color(0xFF3B9EFF);
  static const secondary = Color(0xFF3B9EFF), secondaryDark = Color(0xFF3B9EFF);
  static const text = Color(0xFF14243A), textDark = Color(0xFFF8FAFC);
  /// Secondary text: at least 4.5:1 on white and on the card tint.
  static const muted = Color(0xFF5B6B82), mutedDark = Color(0xFFCBD5E1);
  static const border = Color(0xFFE3ECF8), borderDark = Color(0xFF223458);
  /// Input outline: needs 3:1 against the surface, unlike decorative borders.
  static const outline = Color(0xFF6B7C9E);
  static const success = Color(0xFF166534), successDark = Color(0xFF86EFAC);
  static const warning = Color(0xFF92400E), warningDark = Color(0xFFFCD34D);
  static const error = Color(0xFFB91C1C), errorDark = Color(0xFFFCA5A5);
  static const info = Color(0xFF1D4ED8), infoDark = Color(0xFF93C5FD);

  /// Skeleton placeholders: a base tone and a lighter sweep, tuned per mode so
  /// dark screens never flash white while loading.
  static const skeleton = Color(0xFFE8EEF7), skeletonDark = Color(0xFF1A2B4F);
  static const skeletonHighlight = Color(0xFFF6F9FD),
      skeletonHighlightDark = Color(0xFF263B66);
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
  static const entrance = Duration(milliseconds: 320);
  static const stagger = Duration(milliseconds: 45);
  static const countUp = Duration(milliseconds: 700);
  static const Curve curve = Curves.easeOutCubic;
}
