import 'package:material_ui/material_ui.dart';
import '../tokens/tokens.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final d = b == Brightness.dark;
    final surface = d ? AppColors.surfaceDark : AppColors.surface;
    final text = d ? AppColors.textDark : AppColors.text;
    final line = d ? AppColors.borderDark : AppColors.border;
    final primary = d ? AppColors.primaryDark : AppColors.primary;
    final onPrimary = d ? AppColors.text : AppColors.surface;
    final error = d ? AppColors.errorDark : AppColors.error;
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: b)
        .copyWith(
      primary: primary,
      onPrimary: onPrimary,
      secondary: d ? AppColors.secondaryDark : AppColors.secondary,
      onSecondary: onPrimary,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: d ? AppColors.mutedDark : AppColors.muted,
      outline: AppColors.outline,
      outlineVariant: line,
      error: error,
      onError: onPrimary,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg));
    const min = Size(AppSpacing.touch, 52);
    OutlineInputBorder input(Color c, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: c, width: width),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: d ? AppColors.backgroundDark : AppColors.background,
      textTheme: AppTypography.textTheme(text),
      dividerColor: line,
      appBarTheme: AppBarTheme(
        backgroundColor: d ? AppColors.backgroundDark : AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 18),
        fillColor: surface,
        enabledBorder: input(AppColors.outline),
        focusedBorder: input(primary, 2),
        errorBorder: input(error),
        focusedErrorBorder: input(error, 2),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: min,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: min,
          shape: shape,
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: min, shape: shape),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: d ? AppColors.surfaceDark : AppColors.surface,
        elevation: 0,
        indicatorColor: AppColors.secondary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: d ? text : AppColors.primary)),
      ),
      cardTheme: CardThemeData(
        color: d ? surface : const Color(0xFFF5F9FF),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: line),
        ),
      ),
      chipTheme: ChipThemeData(backgroundColor: surface, side: BorderSide(color: line), shape: shape),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: surface, showDragHandle: true),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: shape),
    );
  }
}
