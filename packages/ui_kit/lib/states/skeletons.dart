import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.dart';

Color _base(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? AppColors.skeletonDark
    : AppColors.skeleton;

Color _highlight(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.skeletonHighlightDark
        : AppColors.skeletonHighlight;

/// A placeholder block in the skeleton tone for the current theme.
///
/// A null [width] fills the available width; a null [height] fills the
/// available height (use inside a bounded parent such as `AspectRatio`).
class SanchariSkeletonBox extends StatelessWidget {
  const SanchariSkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = AppRadius.sm,
    this.circle = false,
  });

  final double? width;
  final double? height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: _base(context),
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(radius),
        ),
      );
}

/// Sweeps a soft highlight across its [child] (usually skeleton boxes).
/// With reduced motion the sweep is skipped and the static tone shows.
class SanchariShimmer extends StatefulWidget {
  const SanchariShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<SanchariShimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<SanchariShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: AppMotion.shimmer);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final base = _base(context), highlight = _highlight(context);
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (_, child) {
        final shift = -2.0 + 4.0 * _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(shift, -0.3),
            end: Alignment(shift + 2, 0.3),
            colors: [base, highlight, base],
            stops: const [0.25, 0.5, 0.75],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// A skeleton shaped like `TripCard`: 16:9 cover, destination, title, price.
class SanchariTripCardSkeleton extends StatelessWidget {
  const SanchariTripCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AspectRatio(
                aspectRatio: 16 / 9,
                child: SanchariSkeletonBox(height: null, radius: 0),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: const [
                    SanchariSkeletonBox(width: 120, height: 12),
                    SanchariSkeletonBox(height: 18),
                    FractionallySizedBox(
                      widthFactor: 0.6,
                      child: SanchariSkeletonBox(height: 18),
                    ),
                    SanchariSkeletonBox(width: 96, height: 22),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// A skeleton shaped like a list row: round icon, two text lines.
class SanchariTileSkeleton extends StatelessWidget {
  const SanchariTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            SanchariSkeletonBox(width: 40, height: 40, circle: true),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.55,
                    child: SanchariSkeletonBox(height: 14),
                  ),
                  SanchariSkeletonBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      );
}

/// A skeleton shaped like the trip detail page: hero, then section cards.
class SanchariDetailSkeleton extends StatelessWidget {
  const SanchariDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          const SanchariSkeletonBox(height: 240, radius: AppRadius.lg),
          for (var i = 0; i < 3; i++)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    SanchariSkeletonBox(width: 40, height: 40, circle: true),
                    Expanded(child: SanchariSkeletonBox(height: 16)),
                  ],
                ),
              ),
            ),
        ],
      );
}

/// A skeleton shaped like the profile page: header card, then form fields.
class SanchariProfileSkeleton extends StatelessWidget {
  const SanchariProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          SanchariSkeletonBox(height: 104, radius: AppRadius.lg),
          SanchariSkeletonBox(height: 56, radius: AppRadius.lg),
          SanchariSkeletonBox(height: 56, radius: AppRadius.lg),
          SanchariSkeletonBox(height: 52, radius: AppRadius.lg),
        ],
      );
}
