import 'package:material_ui/material_ui.dart';
import '../tokens/tokens.dart';
import '../components/buttons.dart';

class SanchariShimmerSkeleton extends StatefulWidget {
  const SanchariShimmerSkeleton.card({super.key}) : count = 1, height = 200;
  const SanchariShimmerSkeleton.list({super.key, this.count = 3}) : height = 64;

  final int count;
  final double height;

  @override
  State<SanchariShimmerSkeleton> createState() => _ShimmerState();
}

class _ShimmerState extends State<SanchariShimmerSkeleton> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: AppMotion.shimmer, lowerBound: 0.4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading content',
        child: FadeTransition(
          opacity: _controller,
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < widget.count; i++)
                Container(
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
            ],
          ),
        ),
      );
}

class SanchariEmptyState extends StatelessWidget {
  const SanchariEmptyState({super.key, required this.icon, required this.title, required this.subtitle, this.actionLabel, this.onAction});

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                  child: Icon(icon, size: 40, color: AppColors.secondary),
                ),
              ),
              Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              Text(subtitle, textAlign: TextAlign.center),
              if (actionLabel != null && onAction != null) SanchariPrimaryButton(label: actionLabel!, onPressed: onAction),
            ],
          ),
        ),
      );
}

class SanchariErrorState extends StatelessWidget {
  const SanchariErrorState({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SanchariEmptyState(
        icon: Icons.error_outline,
        title: 'Something went wrong',
        subtitle: message,
        actionLabel: 'Retry',
        onAction: onRetry,
      );
}

/// Presentation only: the caller supplies connectivity through [isOffline].
class SanchariOfflineBanner extends StatelessWidget {
  const SanchariOfflineBanner({super.key, required this.isOffline});

  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    if (!isOffline) return const SizedBox.shrink();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = dark ? AppColors.warningDark : AppColors.warning;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        color: color.withValues(alpha: 0.1),
        child: Text('You are offline', textAlign: TextAlign.center, style: TextStyle(color: color)),
      ),
    );
  }
}
