import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

/// Heart toggle. 48dp tap target, announces its saved state.
class WishlistButton extends ConsumerWidget {
  const WishlistButton(this.tripId, {super.key});
  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(wishlistProvider).hasValue;
    final saved = ref.watch(wishlistedTripIdsProvider).contains(tripId);
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: saved ? 'Remove from wishlist' : 'Save to wishlist',
      isSelected: saved,
      icon: const Icon(Icons.favorite_border),
      selectedIcon: Icon(Icons.favorite, color: scheme.error),
      onPressed: !ready
          ? null
          : () async {
              try {
                await ref.read(wishlistProvider.notifier).toggle(tripId);
              } catch (_) {
                if (context.mounted) SanchariToast.error(context, 'Could not update wishlist.');
              }
            },
    );
  }
}

class TripCard extends StatelessWidget {
  const TripCard(this.trip, {super.key});
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final days = '${trip.durationDays} ${trip.durationDays == 1 ? 'day' : 'days'}';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: SanchariSurfaceCard(
        onTap: () => context.push('/trips/${trip.id}'),
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ExcludeSemantics(child: SanchariCoverImage(url: trip.coverImageUrl)),
              ),
              if (trip.ratingCount > 0)
                Positioned(
                  left: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                  child: _RatingPill(average: trip.ratingAvg, count: trip.ratingCount),
                ),
              Positioned(
                top: AppSpacing.xs,
                right: AppSpacing.xs,
                child: Material(
                  color: theme.colorScheme.surface.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: WishlistButton(trip.id),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(trip.title, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Row(spacing: AppSpacing.xs, children: [
                    Icon(Icons.location_on_outlined, size: 16, color: muted),
                    Expanded(
                      child: Text(
                        '${trip.destination} · $days',
                        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.xs),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: 'From ', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                    TextSpan(
                      text: formatInr(trip.basePrice),
                      style: AppTypography.tabular(theme.textTheme.titleMedium),
                    ),
                  ])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.average, required this.count});
  final double average;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Rated ${average.toStringAsFixed(1)} out of 5 from $count ${count == 1 ? 'review' : 'reviews'}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.xs, children: [
            const Icon(Icons.star_rounded, size: 16, color: Color(0xFFD97706)),
            Text(
              average.toStringAsFixed(1),
              style: AppTypography.tabular(theme.textTheme.labelLarge),
            ),
            Text(
              '($count)',
              style: AppTypography.tabular(theme.textTheme.bodySmall)
                  .copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ]),
        ),
      ),
    );
  }
}
