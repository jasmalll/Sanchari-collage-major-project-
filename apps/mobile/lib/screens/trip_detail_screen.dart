import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/async_states.dart';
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
    final selectedDeparture = open.where((d) => d.id == selected).firstOrNull;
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
        loading: () => const ContentColumn(
          child: Padding(padding: EdgeInsets.all(AppSpacing.md), child: SanchariShimmerSkeleton.detail()),
        ),
        error: (e, _) => LoadFailure(
          error: e,
          fallback: 'Could not load this trip.',
          onRetry: () => ref.invalidate(tripDetailProvider(widget.tripId)),
        ),
        data: (b) => ContentColumn(child: _body(context, b, selected)),
      ),
      bottomNavigationBar: detail.hasValue
          ? _BookBar(
              pricePerSeat: selectedDeparture?.pricePerSeat,
              onPressed: selected == null
                  ? null
                  : () => context.push('/trips/${widget.tripId}/book?departureId=$selected'),
            )
          : null,
    );
  }

  Widget _body(BuildContext context, TripDetailBundle b, String? selected) {
    final trip = b.trip;
    final dates = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final included = {...trip.inclusions, for (final f in b.facilities) if (f.isIncluded) f.name};
    final excluded = {...trip.exclusions, for (final f in b.facilities) if (!f.isIncluded) f.name};
    final repo = b.images.isEmpty ? null : ref.read(tripRepositoryProvider);
    final sections = <Widget>[
      TripHero(
        title: trip.title,
        subtitle: '${trip.destination} · ${trip.durationDays} days / ${trip.durationNights} nights',
        tags: [?trip.category, ?trip.difficulty],
        images: b.images.isEmpty
            ? [(trip.coverImageUrl, trip.title)]
            : [
                for (final (i, image) in b.images.indexed)
                  (repo!.imageUrl(image.storagePath), '${trip.title}, photo ${i + 1}'),
              ],
      ),
      DetailCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: AppSpacing.sm,
            spacing: AppSpacing.md,
            children: [
              if (trip.ratingCount > 0)
                Semantics(
                  label: 'Rated ${trip.ratingAvg.toStringAsFixed(1)} out of 5 from ${trip.ratingCount} '
                      '${trip.ratingCount == 1 ? 'review' : 'reviews'}',
                  excludeSemantics: true,
                  child: Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.xs, children: [
                    const Icon(Icons.star_rounded, size: 20, color: Color(0xFFD97706)),
                    Text(trip.ratingAvg.toStringAsFixed(1), style: AppTypography.tabular(theme.textTheme.titleMedium)),
                    Text(
                      '(${trip.ratingCount} ${trip.ratingCount == 1 ? 'review' : 'reviews'})',
                      style: AppTypography.tabular(theme.textTheme.bodyMedium).copyWith(color: muted),
                    ),
                  ]),
                )
              else
                Text('No reviews yet', style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
              Text.rich(TextSpan(children: [
                TextSpan(text: 'From ', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                TextSpan(text: formatInr(trip.basePrice), style: AppTypography.tabular(theme.textTheme.titleMedium)),
              ])),
            ],
          ),
        ),
      ),
      if (b.organizerName != null)
        DetailCard(
          child: ListTile(
            leading: const Icon(Icons.storefront_outlined, color: tripSky),
            title: Text('Hosted by ${b.organizerName}'),
            subtitle: b.organizerStatus == 'verified' ? const Text('Verified organizer') : null,
          ),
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
      if (b.departures.isEmpty)
        Text('No upcoming departures.', style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
      for (final d in b.departures)
        DetailCard(
          highlighted: d.id == selected,
          child: ListTile(
            enabled: d.remainingSeats > 0,
            selected: d.id == selected,
            minVerticalPadding: AppSpacing.sm,
            leading: Icon(d.id == selected ? Icons.radio_button_checked : Icons.radio_button_off),
            title: Text(
              [d.startDate, d.endDate].nonNulls.map(dates.formatMediumDate).join(' – '),
              style: AppTypography.tabular(theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
            subtitle: Text(
              d.remainingSeats == 0
                  ? 'Sold out'
                  : '${d.remainingSeats} ${d.remainingSeats == 1 ? 'seat' : 'seats'} available',
              style: AppTypography.tabular(theme.textTheme.bodySmall),
            ),
            trailing: Text(formatInr(d.pricePerSeat), style: AppTypography.tabular(theme.textTheme.titleMedium)),
            onTap: () => setState(() => _picked = d.id),
          ),
        ),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: SanchariFadeSlideIn.stagger(sections),
    );
  }
}

/// Sticky booking bar: the selected departure's per-seat price and Book Now.
class _BookBar extends StatelessWidget {
  const _BookBar({required this.pricePerSeat, required this.onPressed});

  final double? pricePerSeat;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final price = pricePerSeat;
    return Material(
      color: theme.colorScheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant))),
        child: SafeArea(
          minimum: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              if (price == null)
                Text(
                  'No seats available on upcoming departures.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              Row(spacing: AppSpacing.md, children: [
                if (price != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Per seat', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                      Text(formatInr(price), style: AppTypography.tabular(theme.textTheme.titleMedium)),
                    ],
                  ),
                Expanded(child: BookNowButton(onPressed: onPressed)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
