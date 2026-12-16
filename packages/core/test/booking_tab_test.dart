import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

void main() {
  BookingTab tab(String status, String end) => BookingSummaryItem.fromJson({
        'id': 'b',
        'booking_reference': 'SN-1',
        'status': status,
        'seats_count': 1,
        'total_amount': 1,
        'trip_departures': {'end_date': end},
      }).tabAt(DateTime(2026, 6, 15, 12));

  test('tabs', () {
    expect(tab('confirmed', '2026-06-15'), BookingTab.upcoming);
    expect(tab('confirmed', '2026-06-14'), BookingTab.completed);
    expect(tab('expired', '2026-07-01'), BookingTab.cancelledOrExpired);
  });
}
