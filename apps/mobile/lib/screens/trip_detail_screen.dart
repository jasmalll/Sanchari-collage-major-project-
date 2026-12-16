import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/trip_card.dart';

class TripDetailScreen extends ConsumerStatefulWidget {
  const TripDetailScreen({super.key, required this.tripId});
  final String tripId;

  @override
  ConsumerState<TripDetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<TripDetailScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(tripDetailProvider(widget.tripId));
    final open = detail.valueOrNull?.departures.where((d) => d.remainingSeats > 0).toList() ?? [];
    final selected = open.any((d) => d.id == _picked) ? _picked : open.firstOrNull?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip details'),
        actions: [WishlistButton(widget.tripId)],
      ),
      body: detail.when(
        loading: () => const SanchariShimmerSkeleton.list(),
        error: (_, _) => SanchariErrorState(
            message: 'Could not load this trip.',
            onRetry: () => ref.invalidate(tripDetailProvider(widget.tripId))),
        data: (b) => _body(context, b, selected),
      ),
      bottomNavigationBar: detail.hasValue
          ? SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.md),
              child: SanchariPrimaryButton(
                label: 'Book Now',
                onPressed: selected == null
                    ? null
                    : () => context.push('/trips/${widget.tripId}/book?departureId=$selected'),
              ),
            )
          : null,
    );
  }

  Widget _body(BuildContext context, TripDetailBundle b, String? selected) {
    final trip = b.trip;
    final dates = MaterialLocalizations.of(context);
    Widget heading(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium));
    final included = {...trip.inclusions, for (final f in b.facilities) if (f.isIncluded) f.name};
    final excluded = {...trip.exclusions, for (final f in b.facilities) if (!f.isIncluded) f.name};
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (b.images.isNotEmpty)
          SizedBox(
            height: 220,
            child: PageView(children: [
              for (final i in b.images)
                Image.network(ref.read(tripRepositoryProvider).imageUrl(i.storagePath),
                    fit: BoxFit.cover,
                    semanticLabel: i.altText ?? trip.title,
                    errorBuilder: (_, _, _) => const Icon(Icons.landscape, size: 48)),
            ]),
          ),
        Text(trip.title, style: Theme.of(context).textTheme.headlineSmall),
        Text('${trip.destination} · ${trip.durationDays} days / ${trip.durationNights} nights'),
        Wrap(spacing: AppSpacing.sm, children: [
          if (trip.category != null) Chip(label: Text(trip.category!)),
          if (trip.difficulty != null) Chip(label: Text(trip.difficulty!)),
        ]),
        if (trip.description != null) Text(trip.description!),
        heading('Itinerary'),
        if (b.itinerary.isEmpty) const Text('Itinerary not published yet.'),
        for (final item in b.itinerary)
          ListTile(
            title: Text('Day ${item.dayNumber}: ${item.title}'),
            subtitle: Text([item.location, item.description].nonNulls.join('\n')),
          ),
        heading('Included'),
        if (included.isEmpty) const Text('Not specified'),
        for (final name in included) Text('✓ $name'),
        heading('Excluded'),
        if (excluded.isEmpty) const Text('Not specified'),
        for (final name in excluded) Text('✕ $name'),
        heading('Upcoming departures'),
        if (b.departures.isEmpty) const Text('No upcoming departures.'),
        for (final d in b.departures)
          ListTile(
            enabled: d.remainingSeats > 0,
            selected: d.id == selected,
            leading: Icon(d.id == selected ? Icons.radio_button_checked : Icons.radio_button_off),
            title: Text([d.startDate, d.endDate].nonNulls.map(dates.formatMediumDate).join(' – ')),
            subtitle: Text(d.remainingSeats == 0 ? 'Sold out' : '${d.remainingSeats} seats available'),
            trailing: Text(formatInr(d.pricePerSeat),
                style: AppTypography.tabular(Theme.of(context).textTheme.titleMedium)),
            onTap: () => setState(() => _picked = d.id),
          ),
      ],
    );
  }
}

/// Route target that Phase 7 replaces with the booking flow.
class BookingHookScreen extends StatelessWidget {
  const BookingHookScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Book trip')),
        body: const SanchariEmptyState(
            icon: Icons.event_available,
            title: 'Booking opens soon',
            subtitle: 'Online booking arrives in the next release.'),
      );
}
