import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/trip_card.dart';
import '../widgets/trip_detail_widgets.dart';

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
        titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        flexibleSpace: const DecoratedBox(decoration: BoxDecoration(gradient: tripGradient)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              shape: const CircleBorder(),
              child: WishlistButton(widget.tripId),
            ),
          ),
        ],
      ),
      body: detail.when(
        loading: () => const Padding(padding: EdgeInsets.all(AppSpacing.md), child: SanchariShimmerSkeleton.list()),
        error: (_, _) => SanchariErrorState(
            message: 'Could not load this trip.',
            onRetry: () => ref.invalidate(tripDetailProvider(widget.tripId))),
        data: (b) => _body(context, b, selected),
      ),
      bottomNavigationBar: detail.hasValue
          ? SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.md),
              child: BookNowButton(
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
    final theme = Theme.of(context);
    final included = {...trip.inclusions, for (final f in b.facilities) if (f.isIncluded) f.name};
    final excluded = {...trip.exclusions, for (final f in b.facilities) if (!f.isIncluded) f.name};
    final repo = b.images.isEmpty ? null : ref.read(tripRepositoryProvider);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        TripHero(
          title: trip.title,
          subtitle: '${trip.destination} · ${trip.durationDays} days / ${trip.durationNights} nights',
          tags: [?trip.category, ?trip.difficulty],
          images: b.images.isEmpty
              ? [(trip.coverImageUrl, trip.title)]
              : [for (final i in b.images) (repo!.imageUrl(i.storagePath), i.altText ?? trip.title)],
        ),
        if (trip.description != null)
          DetailCard(
            child: ListTile(
              leading: const Icon(Icons.info_outline, color: tripSky),
              title: Text(trip.description!, style: theme.textTheme.bodyMedium),
            ),
          ),
        DetailSection(
          icon: Icons.map_outlined,
          title: 'Itinerary',
          emptyText: 'Itinerary not published yet.',
          children: [
            for (final item in b.itinerary)
              ListTile(
                title: Text('Day ${item.dayNumber}: ${item.title}'),
                subtitle: Text([item.location, item.description].nonNulls.join('\n')),
              ),
          ],
        ),
        DetailSection(
          icon: Icons.card_giftcard,
          title: 'Included',
          emptyText: 'Not specified',
          children: [for (final name in included) ListTile(dense: true, leading: const Icon(Icons.check), title: Text(name))],
        ),
        DetailSection(
          icon: Icons.highlight_off,
          title: 'Excluded',
          emptyText: 'Not specified',
          children: [for (final name in excluded) ListTile(dense: true, leading: const Icon(Icons.close), title: Text(name))],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(spacing: AppSpacing.sm, children: [
            const Icon(Icons.calendar_month_outlined, color: tripSky),
            Expanded(child: Text('Upcoming departures', style: theme.textTheme.titleMedium)),
          ]),
        ),
        if (b.departures.isEmpty) const Text('No upcoming departures.'),
        for (final d in b.departures)
          DetailCard(
            highlighted: d.id == selected,
            child: ListTile(
              enabled: d.remainingSeats > 0,
              selected: d.id == selected,
              leading: Icon(d.id == selected ? Icons.radio_button_checked : Icons.radio_button_off),
              title: Text([d.startDate, d.endDate].nonNulls.map(dates.formatMediumDate).join(' – ')),
              subtitle: Text(d.remainingSeats == 0 ? 'Sold out' : '${d.remainingSeats} seats available'),
              trailing: Text(formatInr(d.pricePerSeat), style: AppTypography.tabular(theme.textTheme.titleMedium)),
              onTap: () => setState(() => _picked = d.id),
            ),
          ),
      ],
    );
  }
}
