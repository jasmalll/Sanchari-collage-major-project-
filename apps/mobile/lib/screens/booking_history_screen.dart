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
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My bookings'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ]),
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
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.go('${Routes.bookings}/${b.id}'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      Text(b.reference),
                      SanchariStatusBadge(b.status),
                    ]),
                    const SizedBox(height: 8),
                    Text(b.title, style: Theme.of(context).textTheme.titleMedium),
                    Text(b.destination),
                    Text(b.formattedDates),
                    Text('Seats: ${b.seats}'),
                    Text(
                      b.formattedTotal,
                      style: const TextStyle(
                          fontFeatures: [FontFeature.tabularFigures()]),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
