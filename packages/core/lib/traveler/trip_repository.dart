import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';
import 'trip_cover.dart';

enum TripSortOption {
  newest('created_at', false),
  priceLowToHigh('base_price', true),
  priceHighToLow('base_price', false),
  highestRated('avg_rating', false);

  const TripSortOption(this.column, this.ascending);
  final String column;
  final bool ascending;
}

/// Strips characters that carry meaning in PostgREST filters or LIKE.
String sanitizeSearch(String input) =>
    input.replaceAll(RegExp(r'[,()%_*\\"]'), ' ').trim();

class TripRepository {
  TripRepository(this._client);
  final SupabaseClient _client;

  /// Public URL for a `trip_images.storage_path` in the `trip-images` bucket.
  /// A path that is already a full URL is returned as is.
  String imageUrl(String path) =>
      resolveStorageUrl(path, _client.storage.from('trip-images').getPublicUrl) ??
      '';

  /// Price filters and sorting use trips.base_price, not departure overrides.
  Future<List<Trip>> searchTrips({
    String? query,
    String? category,
    String? destination,
    double? minPrice,
    double? maxPrice,
    int? maxDays,
    DateTime? departureAfter,
    TripSortOption sortBy = TripSortOption.newest,
    int page = 0,
    int pageSize = 10,
  }) async {
    final columns = departureAfter == null
        ? '*, trip_images(*)'
        : '*, trip_images(*), trip_departures!inner(start_date, status)';
    var q = _client.from('trips').select(columns).eq('status', 'approved');
    final text = sanitizeSearch(query ?? '');
    if (text.isNotEmpty) {
      q = q.or('title.ilike.%$text%,destination.ilike.%$text%');
    }
    final place = sanitizeSearch(destination ?? '');
    if (place.isNotEmpty) q = q.ilike('destination', '%$place%');
    if (category != null) q = q.eq('category', category);
    if (minPrice != null) q = q.gte('base_price', minPrice);
    if (maxPrice != null) q = q.lte('base_price', maxPrice);
    if (maxDays != null) q = q.lte('duration_days', maxDays);
    if (departureAfter != null) {
      q = q
          .gte('trip_departures.start_date',
              departureAfter.toIso8601String().substring(0, 10))
          .eq('trip_departures.status', 'open');
    }
    final rows = await q
        .order(sortBy.column, ascending: sortBy.ascending)
        .order('id')
        .range(page * pageSize, (page + 1) * pageSize - 1);
    return rows.map(_withCover).toList();
  }

  /// Newest approved trips.
  Future<List<Trip>> fetchFeaturedTrips({int limit = 6}) =>
      searchTrips(pageSize: limit);

  Future<List<Trip>> fetchByIds(Set<String> ids) async {
    if (ids.isEmpty) return [];
    final rows = await _client
        .from('trips')
        .select('*, trip_images(*)')
        .eq('status', 'approved')
        .inFilter('id', ids.toList())
        .order('title');
    return rows.map(_withCover).toList();
  }

  Future<TripDetailBundle> fetchTripDetail(String tripId) async {
    final row = await _client
        .from('trips')
        .select('*, trip_images(*), trip_itinerary(*), trip_facilities(*), '
            'trip_departures(*), organizer_profiles(business_name, verification_status), '
            'reviews(*, review_responses(*))')
        .eq('id', tripId)
        .eq('status', 'approved')
        .single();
    return TripDetailBundle.fromJson(row, DateTime.now());
  }

  Trip _withCover(Map<String, dynamic> row) {
    final images = ((row['trip_images'] as List<dynamic>?) ?? const [])
        .cast<Map<String, dynamic>>()
        .map(TripImage.fromJson)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final trip = Trip.fromJson(row);
    if (images.isEmpty) return trip;
    final cover = images.firstWhere((i) => i.isCover, orElse: () => images.first);
    return Trip.fromJson({...row, 'cover_image_url': imageUrl(cover.storagePath)});
  }
}

List<Map<String, dynamic>> _maps(Object? v) => v == null
    ? []
    : v is Map<String, dynamic>
        ? [v]
        : (v as List<dynamic>).cast<Map<String, dynamic>>();

class TripDetailBundle {
  TripDetailBundle.fromJson(Map<String, dynamic> row, DateTime now)
      : trip = Trip.fromJson(row),
        images = _maps(row['trip_images']).map(TripImage.fromJson).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
        itinerary = _maps(row['trip_itinerary'])
            .map(TripItineraryItem.fromJson)
            .toList()
          ..sort((a, b) => a.dayNumber.compareTo(b.dayNumber)),
        facilities =
            _maps(row['trip_facilities']).map(TripFacility.fromJson).toList(),
        departures = _maps(row['trip_departures'])
            .map(TripDeparture.fromJson)
            .where((d) =>
                d.status == 'open' &&
                !d.startDate.isBefore(DateTime(now.year, now.month, now.day)))
            .toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate)),
        organizerName = _maps(row['organizer_profiles'])
            .firstOrNull?['business_name'] as String?,
        organizerStatus = _maps(row['organizer_profiles'])
            .firstOrNull?['verification_status'] as String?,
        reviews = _maps(row['reviews'])
            .where((r) => r['is_hidden'] != true)
            .toList();

  final Trip trip;
  final List<TripImage> images;
  final List<TripItineraryItem> itinerary;
  final List<TripFacility> facilities;
  final List<TripDeparture> departures;
  final String? organizerName;
  final String? organizerStatus;

  /// Raw rows, each with its nested review_responses.
  final List<Map<String, dynamic>> reviews;
}
