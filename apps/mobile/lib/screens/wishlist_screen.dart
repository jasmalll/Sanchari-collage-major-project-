import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../router/routes.dart';
import '../widgets/async_states.dart';
import '../widgets/trip_card.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final saved = ref.watch(myWishlistProvider);
    final ids = ref.watch(wishlistedTripIdsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: saved.when(
        skipLoadingOnReload: true,
        loading: () => const ContentColumn(
          child: Padding(padding: EdgeInsets.all(AppSpacing.md), child: SanchariShimmerSkeleton.tripCards()),
        ),
        error: (e, _) => LoadFailure(
          error: e,
          fallback: 'Could not load your wishlist.',
          onRetry: () {
            ref.invalidate(wishlistProvider);
            ref.invalidate(myWishlistProvider);
          },
        ),
        data: (trips) {
          final visible = trips.where((t) => ids.contains(t.id)).toList();
          if (visible.isEmpty) {
            return SanchariEmptyState(
              icon: Icons.favorite_border,
              title: 'No saved trips',
              subtitle: 'Tap the heart on a trip to save it.',
              actionLabel: 'Explore trips',
              onAction: () => context.go(Routes.explore),
            );
          }
          return ContentColumn(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(myWishlistProvider.future),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      '${visible.length} saved ${visible.length == 1 ? 'trip' : 'trips'}',
                      style: AppTypography.tabular(theme.textTheme.bodySmall)
                          .copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                  for (final (i, t) in visible.indexed)
                    SanchariFadeSlideIn(key: ValueKey(t.id), index: i, child: TripCard(t)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
