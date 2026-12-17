import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../router/routes.dart';
import '../widgets/trip_card.dart';

class TravelerHomeScreen extends ConsumerWidget {
  const TravelerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(featuredTripsProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Where to next?', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: ListTile(
                leading: const Icon(Icons.search),
                title: const Text('Search trips and destinations'),
                onTap: () => context.go(Routes.explore),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(children: [
              Expanded(child: Text('Featured trips', style: Theme.of(context).textTheme.titleMedium)),
              SanchariGhostButton(label: 'See all', onPressed: () => context.go(Routes.explore)),
            ]),
            const SizedBox(height: AppSpacing.sm),
            ...featured.when(
              loading: () => const [SanchariShimmerSkeleton.card()],
              error: (_, _) => [
                SanchariErrorState(
                    message: 'Could not load trips.',
                    onRetry: () => ref.invalidate(featuredTripsProvider)),
              ],
              data: (trips) => trips.isEmpty
                  ? const [
                      SanchariEmptyState(
                          icon: Icons.landscape,
                          title: 'No trips yet',
                          subtitle: 'Published trips will appear here.'),
                    ]
                  : [for (final t in trips) TripCard(t)],
            ),
          ],
        ),
      ),
    );
  }
}
