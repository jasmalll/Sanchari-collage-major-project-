import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.dart';

enum SanchariBannerTone { info, success, warning, error }

/// A compact, tinted notice: an icon (or spinner), a bold label and an
/// optional message. Colours come from the shared semantic tokens.
class SanchariInfoBanner extends StatelessWidget {
  const SanchariInfoBanner({
    super.key,
    required this.label,
    this.message,
    this.icon = Icons.info_outline,
    this.tone = SanchariBannerTone.info,
    this.showProgress = false,
  });

  final String label;
  final String? message;
  final IconData icon;
  final SanchariBannerTone tone;
  final bool showProgress;

  Color _color(Brightness b) {
    final d = b == Brightness.dark;
    return switch (tone) {
      SanchariBannerTone.info => d ? AppColors.infoDark : AppColors.info,
      SanchariBannerTone.success => d ? AppColors.successDark : AppColors.success,
      SanchariBannerTone.warning => d ? AppColors.warningDark : AppColors.warning,
      SanchariBannerTone.error => d ? AppColors.errorDark : AppColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _color(theme.brightness);
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          child: Row(
            spacing: AppSpacing.sm + 2,
            children: [
              if (showProgress)
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                    semanticsLabel: 'Loading',
                  ),
                )
              else
                Icon(icon, size: 18, color: color),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(color: color),
                    ),
                    if (message != null)
                      Text(message!, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
