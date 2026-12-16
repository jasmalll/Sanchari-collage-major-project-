import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

/// Simulates a PostgREST round-trip: encode to a JSON string and back.
Map<String, dynamic> wire(Map<String, dynamic> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

void main() {
  group('Trip', () {
    final json = <String, dynamic>{
      'id': 'a1',
      'organizer_id': 'o1',
      'title': 'Munnar Tea Trails',
      'slug': 'munnar-tea-trails',
      'destination': 'Munnar',
      'state': 'Kerala',
      'duration_days': 3,
      'duration_nights': 2,
      'base_price': 12500, // numeric columns may arrive as int
      'currency': 'INR',
      'status': 'published',
      'highlights': ['Tea museum', 'Eravikulam'],
      'rating_avg': 4.5,
      'rating_count': 12,
      'created_at': '2026-01-05T10:00:00+00:00',
    };

    test('parses snake_case columns', () {
      final trip = Trip.fromJson(json);
      expect(trip.organizerId, 'o1');
      expect(trip.basePrice, 12500.0);
      expect(trip.durationDays, 3);
      expect(trip.highlights, ['Tea museum', 'Eravikulam']);
      expect(trip.createdAt, DateTime.parse('2026-01-05T10:00:00+00:00'));
    });

    test('applies defaults for missing optional columns', () {
      final trip = Trip.fromJson({
        'id': 'a2',
        'organizer_id': 'o1',
        'title': 'Hampi',
        'destination': 'Hampi',
        'base_price': 9000,
      });
      expect(trip.currency, 'INR');
      expect(trip.status, 'draft');
      expect(trip.inclusions, isEmpty);
      expect(trip.coverImageUrl, isNull);
    });

    test('round-trips through JSON using snake_case keys', () {
      final trip = Trip.fromJson(json);
      final out = wire(trip.toJson());
      expect(out['organizer_id'], 'o1');
      expect(out['base_price'], 12500.0);
      expect(out.containsKey('organizerId'), isFalse);
      expect(Trip.fromJson(out), trip);
    });
  });

  group('TripDeparture', () {
    final json = <String, dynamic>{
      'id': 'd1',
      'trip_id': 'a1',
      'departure_date': '2026-03-14', // Postgres `date` column
      'return_date': '2026-03-16',
      'total_seats': 20,
      'available_seats': 14,
      'price_override': null,
      'status': 'open',
    };

    test('parses date columns and seat counts', () {
      final d = TripDeparture.fromJson(json);
      expect(d.departureDate, DateTime.parse('2026-03-14'));
      expect(d.returnDate, DateTime.parse('2026-03-16'));
      expect(d.totalSeats, 20);
      expect(d.availableSeats, 14);
      expect(d.priceOverride, isNull);
    });

    test('round-trips through JSON', () {
      final d = TripDeparture.fromJson(json);
      final out = wire(d.toJson());
      expect(out['trip_id'], 'a1');
      expect(out['available_seats'], 14);
      expect(TripDeparture.fromJson(out), d);
    });
  });

  group('Booking', () {
    final json = <String, dynamic>{
      'id': 'b1',
      'booking_ref': 'SAN-0001',
      'traveler_id': 'u1',
      'trip_id': 'a1',
      'departure_id': 'd1',
      'status': 'confirmed',
      'seats': 2,
      'subtotal': 25000,
      'discount_amount': 2500.5,
      'tax_amount': 1125,
      'total_amount': 23624.5,
      'coupon_id': 'c1',
      'created_at': '2026-02-01T08:30:00Z',
    };

    test('parses money and relations', () {
      final b = Booking.fromJson(json);
      expect(b.travelerId, 'u1');
      expect(b.departureId, 'd1');
      expect(b.subtotal, 25000.0);
      expect(b.discountAmount, 2500.5);
      expect(b.totalAmount, 23624.5);
      expect(b.currency, 'INR');
      expect(b.couponId, 'c1');
    });

    test('round-trips through JSON', () {
      final b = Booking.fromJson(json);
      final out = wire(b.toJson());
      expect(out['booking_ref'], 'SAN-0001');
      expect(out['total_amount'], 23624.5);
      expect(Booking.fromJson(out), b);
    });

    test('copyWith keeps the model immutable', () {
      final b = Booking.fromJson(json);
      final cancelled = b.copyWith(status: 'cancelled');
      expect(b.status, 'confirmed');
      expect(cancelled.status, 'cancelled');
    });
  });
}
