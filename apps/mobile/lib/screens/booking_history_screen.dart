import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../router/routes.dart';

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    String label(String name, BookingTab tab) {
      final items = bookings.valueOrNull;
      if (items == null) return name;
      final count = items.where((b) => b.tabAt(DateTime.now()) == tab).length;
      return '$name ($count)';
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My bookings'),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.all(AppSpacing.xs),
            indicator: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            tabs: [
              for (final (i, name) in const ['Upcoming', 'Completed', 'Cancelled'].indexed)
                Tab(text: label(name, BookingTab.values[i])),
            ],
          ),
        ),
        body: bookings.when(
          loading: () => const SanchariShimmerSkeleton.list(),
          error: (_, _) => SanchariErrorState(
            message: 'Could not load bookings. Check your connection.',
            onRetry: () => ref.invalidate(myBookingsProvider),
          ),
          data: (items) => TabBarView(children: [
            for (final tab in BookingTab.values)
              _BookingList(
                  items.where((b) => b.tabAt(DateTime.now()) == tab).toList()),
          ]),
        ),
      ),
    );
  }
}

class _BookingList extends ConsumerWidget {
  const _BookingList(this.items);
  final List<BookingSummaryItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return const SanchariEmptyState(
        icon: Icons.luggage_outlined,
        title: 'No bookings here',
        subtitle: 'Bookings in this category will appear here.',
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.refresh(myBookingsProvider.future),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final b = items[i];
          Widget meta(IconData icon, String text) => Row(spacing: AppSpacing.sm, children: [
                Icon(icon, size: 16),
                Expanded(child: Text(text, style: AppTypography.tabular(null))),
              ]);
          final theme = Theme.of(context);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SanchariSurfaceCard(
              onTap: () => context.go('${Routes.bookings}/${b.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.md,
                    children: [
                      SizedBox.square(
                        dimension: 72,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: SanchariCoverImage(
                            url: b.coverImageUrl,
                            semanticLabel: b.title,
                            iconSize: 28,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.xs,
                          children: [
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(b.reference, style: AppTypography.tabular(theme.textTheme.bodySmall)),
                                SanchariStatusBadge(b.status),
                              ],
                            ),
                            Text(b.title, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                  meta(Icons.location_on_outlined, b.destination),
                  meta(Icons.calendar_today_outlined, b.formattedDates),
                  meta(Icons.people_outline, 'Seats: ${b.seats}'),
                  const Divider(height: 1),
                  Row(spacing: AppSpacing.sm, children: [
                    Expanded(
                      child: Text(switch (b.status) {
                        'confirmed' => 'Total paid',
                        'pending_payment' => 'Amount due',
                        _ => 'Total',
                      }),
                    ),
                    Text(b.formattedTotal, style: AppTypography.tabular(theme.textTheme.titleMedium)),
                    const Icon(Icons.chevron_right),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
