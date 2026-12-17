import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

class WishlistButton extends ConsumerWidget {
  const WishlistButton(this.tripId, {super.key});
  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(wishlistProvider).hasValue;
    final saved = ref.watch(wishlistedTripIdsProvider).contains(tripId);
    return IconButton(
      tooltip: saved ? 'Remove from wishlist' : 'Save to wishlist',
      icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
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
    const fallback = Center(child: Icon(Icons.landscape, size: 48));
    final url = trip.coverImageUrl;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/trips/${trip.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: url == null
                      ? fallback
                      : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Material(
                    color: theme.colorScheme.surface,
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
                    Text(trip.title, style: theme.textTheme.titleMedium),
                    Row(spacing: AppSpacing.xs, children: [
                      const Icon(Icons.location_on_outlined, size: 16),
                      Expanded(
                        child: Text('${trip.destination} · ${trip.durationDays} ${trip.durationDays == 1 ? 'day' : 'days'}'),
                      ),
                    ]),
                    Text('From ${formatInr(trip.basePrice)}', style: AppTypography.tabular(theme.textTheme.titleMedium)),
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
