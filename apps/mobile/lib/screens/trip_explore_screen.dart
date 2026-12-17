import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/trip_card.dart';

const _sortLabels = {
  TripSortOption.newest: 'Newest',
  TripSortOption.priceLowToHigh: 'Price: low to high',
  TripSortOption.priceHighToLow: 'Price: high to low',
  TripSortOption.highestRated: 'Highest rated',
};

class TripExploreScreen extends ConsumerStatefulWidget {
  const TripExploreScreen({super.key});

  @override
  ConsumerState<TripExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<TripExploreScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final filter = ref.read(tripFilterProvider.notifier);
      filter.state = filter.state.withQuery(value);
    });
  }

  Future<void> _more() async {
    try {
      await ref.read(tripExploreProvider.notifier).loadMore();
    } catch (_) {
      if (mounted) SanchariToast.error(context, 'Could not load more trips.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(tripFilterProvider);
    final results = ref.watch(tripExploreProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Explore trips'), actions: [
        IconButton(
          tooltip: 'Filters',
          icon: const Icon(Icons.tune),
          onPressed: () => SanchariBottomSheet.show<void>(context, child: _Filters(filter)),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SanchariSearchField(hint: 'Search trips', onChanged: _search),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(spacing: AppSpacing.sm, children: [
              for (final e in _sortLabels.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: filter.sort == e.key,
                  onSelected: (_) => ref.read(tripFilterProvider.notifier).state = TripSearchFilter(
                      query: filter.query,
                      destination: filter.destination,
                      minPrice: filter.minPrice,
                      maxPrice: filter.maxPrice,
                      sort: e.key),
                ),
            ]),
          ),
          Wrap(spacing: AppSpacing.sm, children: [
            if (filter.destination.isNotEmpty) Chip(label: Text(filter.destination)),
            if (filter.minPrice != null) Chip(label: Text('Min ${formatInr(filter.minPrice!)}')),
            if (filter.maxPrice != null) Chip(label: Text('Max ${formatInr(filter.maxPrice!)}')),
          ]),
          const SizedBox(height: AppSpacing.sm),
          ...results.when(
            skipLoadingOnReload: false,
            loading: () => const [SanchariShimmerSkeleton.card()],
            error: (_, _) => [
              SanchariErrorState(
                  message: 'Could not search trips.',
                  onRetry: () => ref.invalidate(tripExploreProvider)),
            ],
            data: (s) => [
              if (s.trips.isEmpty)
                const SanchariEmptyState(
                    icon: Icons.search_off,
                    title: 'No matching trips',
                    subtitle: 'Try a different search or filter.'),
              for (final t in s.trips) TripCard(t),
              if (s.hasMore)
                SanchariSecondaryButton(label: 'Load more', isLoading: s.loadingMore, onPressed: _more),
            ],
          ),
        ],
      ),
    );
  }
}

class _Filters extends ConsumerStatefulWidget {
  const _Filters(this.initial);
  final TripSearchFilter initial;

  @override
  ConsumerState<_Filters> createState() => _FiltersState();
}

class _FiltersState extends ConsumerState<_Filters> {
  late final _place = TextEditingController(text: widget.initial.destination);
  late final _min = TextEditingController(text: widget.initial.minPrice?.toStringAsFixed(0));
  late final _max = TextEditingController(text: widget.initial.maxPrice?.toStringAsFixed(0));
  late var _sort = widget.initial.sort;

  @override
  void dispose() {
    _place.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _close(TripSearchFilter next) {
    ref.read(tripFilterProvider.notifier).state = next;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          SanchariTextField(label: 'Destination', controller: _place),
          SanchariTextField(label: 'Min price (₹)', controller: _min, keyboardType: TextInputType.number),
          SanchariTextField(label: 'Max price (₹)', controller: _max, keyboardType: TextInputType.number),
          Wrap(spacing: AppSpacing.sm, children: [
            for (final e in _sortLabels.entries)
              ChoiceChip(
                  label: Text(e.value),
                  selected: _sort == e.key,
                  onSelected: (_) => setState(() => _sort = e.key)),
          ]),
          SanchariPrimaryButton(
            label: 'Apply',
            onPressed: () => _close(TripSearchFilter(
                query: ref.read(tripFilterProvider).query,
                destination: _place.text.trim(),
                minPrice: double.tryParse(_min.text.trim()),
                maxPrice: double.tryParse(_max.text.trim()),
                sort: _sort)),
          ),
          SanchariSecondaryButton(
            label: 'Reset filters',
            onPressed: () => _close(TripSearchFilter(query: ref.read(tripFilterProvider).query)),
          ),
        ],
      );
}
