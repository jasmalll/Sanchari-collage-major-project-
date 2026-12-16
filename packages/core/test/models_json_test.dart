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
      'avg_rating': 4.5,
      'review_count': 12,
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
}
