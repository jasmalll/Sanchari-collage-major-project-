import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'trip_repository.dart';
import 'wishlist_repository.dart';

final featuredTripsProvider = FutureProvider.autoDispose<List<Trip>>(
    (ref) => ref.watch(tripRepositoryProvider).fetchFeaturedTrips());

final tripDetailProvider = FutureProvider.autoDispose
    .family<TripDetailBundle, String>((ref, tripId) =>
        ref.watch(tripRepositoryProvider).fetchTripDetail(tripId));

final wishlistedTripIdsProvider = Provider<Set<String>>(
    (ref) => ref.watch(wishlistProvider).valueOrNull ?? const <String>{});

/// Refetches whenever the saved ids change.
final myWishlistProvider = FutureProvider.autoDispose<List<Trip>>((ref) async {
  final repo = ref.watch(tripRepositoryProvider);
  return repo.fetchByIds(await ref.watch(wishlistProvider.future));
});

class TripSearchFilter {
  const TripSearchFilter({
    this.query = '',
    this.destination = '',
    this.minPrice,
    this.maxPrice,
    this.sort = TripSortOption.newest,
  });

  final String query;
  final String destination;
  final double? minPrice;
  final double? maxPrice;
  final TripSortOption sort;

  TripSearchFilter withQuery(String value) => TripSearchFilter(
      query: value,
      destination: destination,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sort: sort);

  TripSearchFilter withSort(TripSortOption value) => TripSearchFilter(
      query: query,
      destination: destination,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sort: value);

  TripSearchFilter withDestination(String value) => TripSearchFilter(
      query: query,
      destination: value,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sort: sort);

  /// Pass null to clear the minimum price.
  TripSearchFilter withMinPrice(double? value) => TripSearchFilter(
      query: query,
      destination: destination,
      minPrice: value,
      maxPrice: maxPrice,
      sort: sort);

  /// Pass null to clear the maximum price.
  TripSearchFilter withMaxPrice(double? value) => TripSearchFilter(
      query: query,
      destination: destination,
      minPrice: minPrice,
      maxPrice: value,
      sort: sort);

  /// Destination and price bounds (not the search text or sort).
  int get activeCount =>
      (destination.isNotEmpty ? 1 : 0) +
      (minPrice != null ? 1 : 0) +
      (maxPrice != null ? 1 : 0);
}

final tripFilterProvider =
    StateProvider<TripSearchFilter>((ref) => const TripSearchFilter());

class ExploreState {
  const ExploreState(this.trips, {this.hasMore = false, this.loadingMore = false});
  final List<Trip> trips;
  final bool hasMore;
  final bool loadingMore;
}

class TripExploreNotifier extends AutoDisposeAsyncNotifier<ExploreState> {
  static const pageSize = 10;
  int _page = 0;
  int _generation = 0;

  Future<List<Trip>> _fetch(TripSearchFilter f, int page) =>
      ref.read(tripRepositoryProvider).searchTrips(
          query: f.query,
          destination: f.destination,
          minPrice: f.minPrice,
          maxPrice: f.maxPrice,
          sortBy: f.sort,
          page: page,
          pageSize: pageSize);

  @override
  Future<ExploreState> build() async {
    ref.onDispose(() => _generation++);
    final filter = ref.watch(tripFilterProvider);
    _page = 0;
    final trips = await _fetch(filter, 0);
    return ExploreState(trips, hasMore: trips.length == pageSize);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (state.isLoading || current == null || !current.hasMore || current.loadingMore) return;
    final generation = _generation;
    state = AsyncData(ExploreState(current.trips, hasMore: true, loadingMore: true));
    try {
      final next = await _fetch(ref.read(tripFilterProvider), _page + 1);
      if (generation != _generation) return;
      _page++;
      state = AsyncData(ExploreState([...current.trips, ...next],
          hasMore: next.length == pageSize));
    } catch (_) {
      if (generation != _generation) return;
      state = AsyncData(current);
      rethrow;
    }
  }
}

final tripExploreProvider =
    AsyncNotifierProvider.autoDispose<TripExploreNotifier, ExploreState>(
        TripExploreNotifier.new);
