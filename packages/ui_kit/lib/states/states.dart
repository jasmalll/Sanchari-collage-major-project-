import 'package:material_ui/material_ui.dart';
import '../tokens/tokens.dart';
import '../components/buttons.dart';
import 'skeletons.dart';

enum _SkeletonShape { block, tripCard, tile, detail, profile }

/// Loading placeholder with a shimmer sweep. Use a shaped constructor so the
/// skeleton matches the content that replaces it.
///
/// It never scrolls and never overflows: content taller than the space it is
/// given is simply clipped.
class SanchariShimmerSkeleton extends StatelessWidget {
  const SanchariShimmerSkeleton.card({super.key})
      : count = 1,
        height = 200,
        _shape = _SkeletonShape.block;
  const SanchariShimmerSkeleton.list({super.key, this.count = 3})
      : height = 64,
        _shape = _SkeletonShape.block;

  /// Trip-card shaped placeholders (Home, Explore, Wishlist).
  const SanchariShimmerSkeleton.tripCards({super.key, this.count = 2})
      : height = 0,
        _shape = _SkeletonShape.tripCard;

  /// List-row placeholders (Notifications).
  const SanchariShimmerSkeleton.tiles({super.key, this.count = 6})
      : height = 0,
        _shape = _SkeletonShape.tile;

  /// Trip detail placeholder.
  const SanchariShimmerSkeleton.detail({super.key})
      : count = 1,
        height = 0,
        _shape = _SkeletonShape.detail;

  /// Profile placeholder.
  const SanchariShimmerSkeleton.profile({super.key})
      : count = 1,
        height = 0,
        _shape = _SkeletonShape.profile;

  final int count;
  final double height;
  final _SkeletonShape _shape;

  Widget _content() => switch (_shape) {
        _SkeletonShape.block => Column(
            spacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < count; i++)
                SanchariSkeletonBox(height: height, radius: AppRadius.md),
            ],
          ),
        _SkeletonShape.tripCard => Column(
            children: [
              for (var i = 0; i < count; i++) const SanchariTripCardSkeleton(),
            ],
          ),
        _SkeletonShape.tile => Column(
            children: [
              for (var i = 0; i < count; i++) const SanchariTileSkeleton(),
            ],
          ),
        _SkeletonShape.detail => const SanchariDetailSkeleton(),
        _SkeletonShape.profile => const SanchariProfileSkeleton(),
      };

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading content',
        excludeSemantics: true,
        child: SingleChildScrollView(
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          child: SanchariShimmer(child: _content()),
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
