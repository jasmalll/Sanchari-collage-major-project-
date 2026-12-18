import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import '../widgets/async_states.dart';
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

  void _setFilter(TripSearchFilter next) => ref.read(tripFilterProvider.notifier).state = next;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filter = ref.watch(tripFilterProvider);
    final results = ref.watch(tripExploreProvider);
    final active = filter.activeCount;
    final hasCriteria = active > 0 || filter.query.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Explore trips'), actions: [
        IconButton(
          tooltip: active == 0 ? 'Filters' : 'Filters, $active applied',
          icon: Badge(
            isLabelVisible: active > 0,
            label: Text('$active', style: AppTypography.tabular(null)),
            child: const Icon(Icons.tune),
          ),
          onPressed: () => SanchariBottomSheet.show<void>(context, child: _Filters(filter)),
        ),
      ]),
      body: ContentColumn(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(tripExploreProvider.future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                      onSelected: (_) => _setFilter(filter.withSort(e.key)),
                    ),
                ]),
              ),
              if (active > 0)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Wrap(spacing: AppSpacing.sm, children: [
                    if (filter.destination.isNotEmpty)
                      InputChip(
                        label: Text(filter.destination),
                        deleteButtonTooltipMessage: 'Remove destination filter',
                        onDeleted: () => _setFilter(filter.withDestination('')),
                      ),
                    if (filter.minPrice != null)
                      InputChip(
                        label: Text('Min ${formatInr(filter.minPrice!)}', style: AppTypography.tabular(null)),
                        deleteButtonTooltipMessage: 'Remove minimum price filter',
                        onDeleted: () => _setFilter(filter.withMinPrice(null)),
                      ),
                    if (filter.maxPrice != null)
                      InputChip(
                        label: Text('Max ${formatInr(filter.maxPrice!)}', style: AppTypography.tabular(null)),
                        deleteButtonTooltipMessage: 'Remove maximum price filter',
                        onDeleted: () => _setFilter(filter.withMaxPrice(null)),
                      ),
                  ]),
                ),
              const SizedBox(height: AppSpacing.sm),
              ...results.when(
                skipLoadingOnReload: false,
                loading: () => const [SanchariShimmerSkeleton.tripCards()],
                error: (e, _) => [
                  LoadFailure(
                    error: e,
                    fallback: 'Could not search trips.',
                    onRetry: () => ref.invalidate(tripExploreProvider),
                  ),
                ],
                data: (s) => [
                  if (s.trips.isEmpty)
                    SanchariEmptyState(
                      icon: Icons.search_off,
                      title: 'No matching trips',
                      subtitle: 'Try a different search or filter.',
                      actionLabel: active > 0 ? 'Clear filters' : null,
                      onAction: active > 0
                          ? () => _setFilter(TripSearchFilter(query: filter.query, sort: filter.sort))
                          : null,
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        '${s.trips.length}${s.hasMore ? '+' : ''} ${s.trips.length == 1 && !s.hasMore ? 'trip' : 'trips'}${hasCriteria ? ' found' : ''}',
                        style: AppTypography.tabular(theme.textTheme.bodySmall)
                            .copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    for (final (i, t) in s.trips.indexed)
                      SanchariFadeSlideIn(key: ValueKey(t.id), index: i, child: TripCard(t)),
                  ],
                  if (s.hasMore)
                    SanchariSecondaryButton(label: 'Load more', isLoading: s.loadingMore, onPressed: _more),
                ],
              ),
            ],
          ),
        ),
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

  void _apply() {
    var min = double.tryParse(_min.text.trim());
    var max = double.tryParse(_max.text.trim());
    if (min != null && max != null && min > max) (min, max) = (max, min);
    _close(TripSearchFilter(
      query: ref.read(tripFilterProvider).query,
      destination: _place.text.trim(),
      minPrice: min,
      maxPrice: max,
      sort: _sort,
    ));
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
          SanchariPrimaryButton(label: 'Apply', onPressed: _apply),
          SanchariSecondaryButton(
            label: 'Reset filters',
            onPressed: () => _close(TripSearchFilter(query: ref.read(tripFilterProvider).query)),
          ),
        ],
      );
}
