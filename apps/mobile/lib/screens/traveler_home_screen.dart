import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../router/routes.dart';
import '../widgets/async_states.dart';
import '../widgets/trip_card.dart';

class TravelerHomeScreen extends ConsumerWidget {
  const TravelerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final name = ref.watch(currentUserProfileProvider).valueOrNull?.fullName?.trim();
    final unread = ref.watch(unreadNotificationCountProvider);
    final featured = ref.watch(featuredTripsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(name == null || name.isEmpty ? 'Welcome' : 'Hi $name'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push(Routes.notifications),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread', style: AppTypography.tabular(null)),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: ContentColumn(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(featuredTripsProvider.future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              SanchariFadeSlideIn(
                child: Text('Where to next?', style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(height: AppSpacing.md),
              SanchariFadeSlideIn(
                index: 1,
                child: Semantics(
                  button: true,
                  label: 'Search trips and destinations',
                  excludeSemantics: true,
                  onTap: () => context.go(Routes.explore),
                  child: SanchariSurfaceCard(
                    onTap: () => context.go(Routes.explore),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: Row(spacing: AppSpacing.sm, children: [
                        Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
                        Expanded(
                          child: Text(
                            'Search trips and destinations',
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(children: [
                Expanded(child: Text('Featured trips', style: theme.textTheme.titleMedium)),
                SanchariGhostButton(label: 'See all', onPressed: () => context.go(Routes.explore)),
              ]),
              const SizedBox(height: AppSpacing.sm),
              ...featured.when(
                loading: () => const [SanchariShimmerSkeleton.tripCards()],
                error: (e, _) => [
                  LoadFailure(
                    error: e,
                    fallback: 'Could not load trips.',
                    onRetry: () => ref.invalidate(featuredTripsProvider),
                  ),
                ],
                data: (trips) => trips.isEmpty
                    ? const [
                        SanchariEmptyState(
                          icon: Icons.landscape,
                          title: 'No trips yet',
                          subtitle: 'Published trips will appear here.',
                        ),
                      ]
                    : [
                        for (final (i, t) in trips.indexed)
                          SanchariFadeSlideIn(key: ValueKey(t.id), index: i + 2, child: TripCard(t)),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
