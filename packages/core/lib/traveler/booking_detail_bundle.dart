import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';

/// PostgREST returns an embedded relation as an object, a list or null.
List<Map<String, dynamic>> _rows(Object? value) => switch (value) {
      null => const [],
      final Map<String, dynamic> row => [row],
      _ => (value as List<dynamic>).cast<Map<String, dynamic>>(),
    };

/// Everything the booking detail screen shows.
@immutable
class BookingDetailBundle {
  const BookingDetailBundle({
    required this.booking,
    required this.tripTitle,
    required this.tripDestination,
    this.tripCoverUrl,
    this.departure,
    this.travelers = const [],
    this.statusHistory = const [],
    this.payments = const [],
  });

  /// [imageUrl] turns a `trip_images.storage_path` into a public URL.
  factory BookingDetailBundle.fromJson(
    Map<String, dynamic> j, {
    String Function(String path)? imageUrl,
  }) {
    final trip = _rows(j['trips']).firstOrNull;
    final departure = _rows(j['trip_departures']).firstOrNull;
    return BookingDetailBundle(
      booking: Booking.fromJson(j),
      tripTitle: trip?['title'] as String? ?? 'Trip unavailable',
      tripDestination: trip?['destination'] as String? ?? '',
      tripCoverUrl: _coverUrl(trip, imageUrl),
      departure: departure == null ? null : TripDeparture.fromJson(departure),
      travelers: List.unmodifiable(
          _rows(j['booking_travelers']).map(BookingTraveler.fromJson)),
      statusHistory: List.unmodifiable(_rows(j['booking_status_history'])
          .map(BookingStatusHistory.fromJson)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt))),
      payments:
          List.unmodifiable(_rows(j['payments']).map(Payment.fromJson)),
    );
  }

  static String? _coverUrl(
    Map<String, dynamic>? trip,
    String Function(String path)? imageUrl,
  ) {
    if (trip == null) return null;
    final images = _rows(trip['trip_images']).toList()
      ..sort((a, b) => ((a['sort_order'] as num?) ?? 0)
          .compareTo((b['sort_order'] as num?) ?? 0));
    if (images.isEmpty) return trip['cover_image_url'] as String?;
    final cover = images.firstWhere((i) => i['is_cover'] == true,
        orElse: () => images.first);
    final direct = cover['image_url'] as String?;
    if (direct != null && direct.isNotEmpty) return direct;
    final path = cover['storage_path'] as String?;
    return path == null ? null : imageUrl?.call(path);
  }

  final Booking booking;
  final String tripTitle;
  final String tripDestination;
  final String? tripCoverUrl;
  final TripDeparture? departure;
  final List<BookingTraveler> travelers;
  final List<BookingStatusHistory> statusHistory;
  final List<Payment> payments;

  static String formatDate(DateTime date) =>
      DateFormat('d MMM yyyy').format(date);

  static String formatDateTime(DateTime date) =>
      DateFormat('d MMM yyyy, h:mm a').format(date.toLocal());

  String get formattedDates {
    final d = departure;
    if (d == null) return 'Dates unavailable';
    return [d.startDate, d.endDate].nonNulls.map(formatDate).join(' – ');
  }
}
