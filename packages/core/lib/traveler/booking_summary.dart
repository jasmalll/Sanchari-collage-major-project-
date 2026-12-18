import 'package:intl/intl.dart';

import 'trip_cover.dart';

enum BookingTab { upcoming, completed, cancelledOrExpired }

class BookingSummaryItem {
  /// [imageUrl] turns a `trip_images.storage_path` into a public URL.
  BookingSummaryItem.fromJson(
    Map<String, dynamic> j, {
    String Function(String path)? imageUrl,
  })  : id = j['id'] as String,
        reference = j['booking_reference'] as String,
        status = j['status'] as String,
        seats = (j['seats_count'] as num).toInt(),
        total = (j['total_amount'] as num).toDouble(),
        title = (j['trips'] as Map<String, dynamic>?)?['title'] as String? ??
            'Trip unavailable',
        destination = (j['trips'] as Map<String, dynamic>?)?['destination']
                as String? ??
            '',
        coverImageUrl = resolveTripCoverUrl(
            embeddedRows(j['trips']).firstOrNull, imageUrl),
        startDate = _date(j, 'start_date'),
        endDate = _date(j, 'end_date');

  static DateTime? _date(Map<String, dynamic> j, String key) => DateTime.tryParse(
      (j['trip_departures'] as Map<String, dynamic>?)?[key] as String? ?? '');

  final String id;
  final String reference;
  final String status;
  final int seats;
  final double total;
  final String title;
  final String destination;

  /// Null when the trip has no image; callers show a fallback.
  final String? coverImageUrl;
  final DateTime? startDate;
  final DateTime? endDate;

  String get formattedTotal =>
      NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(total);

  String get formattedDates => [startDate, endDate]
      .nonNulls
      .map(DateFormat('d MMM yyyy').format)
      .join(' – ');

  /// A confirmed trip is completed the day after it ends.
  BookingTab tabAt(DateTime now) {
    if (const {'cancelled', 'expired', 'refund_requested', 'refunded'}
        .contains(status)) {
      return BookingTab.cancelledOrExpired;
    }
    final last = endDate ?? startDate;
    final today = DateTime(now.year, now.month, now.day);
    return status == 'confirmed' && last != null && last.isBefore(today)
        ? BookingTab.completed
        : BookingTab.upcoming;
  }
}
