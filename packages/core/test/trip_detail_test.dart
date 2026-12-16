import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

void main() {
  test('bundle parses departures and clamps remaining seats', () {
    final bundle = TripDetailBundle.fromJson({
      'id': 't',
      'organizer_id': 'o',
      'title': 'Munnar',
      'destination': 'Munnar',
      'base_price': 100,
      'trip_departures': [
        {
          'id': 'd',
          'trip_id': 't',
          'start_date': '2030-01-01',
          'price_per_seat': 100,
          'total_seats': 5,
          'booked_seats': 7,
        },
      ],
    }, DateTime(2026));
    expect(bundle.departures.single.remainingSeats, 0);
  });
}
