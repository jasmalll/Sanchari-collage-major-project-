import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

Map<String, dynamic> row() => <String, dynamic>{
      'id': 'b1',
      'booking_reference': 'SN-ABC123',
      'user_id': 'u1',
      'trip_id': 't1',
      'departure_id': 'd1',
      'organizer_id': 'o1',
      'seats_count': 2,
      'unit_price': 1000,
      'subtotal_amount': 2000,
      'discount_amount': 100,
      'tax_amount': 95,
      'total_amount': 1995,
      'currency': 'INR',
      'status': 'confirmed',
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-02T00:00:00Z',
    };

void main() {
  test('parses every relation and sorts history oldest first', () {
    final bundle = BookingDetailBundle.fromJson({
      ...row(),
      'trips': {
        'title': 'Hampi Weekend',
        'destination': 'Hampi',
        'trip_images': [
          {'storage_path': 'a.jpg', 'sort_order': 0, 'is_cover': false},
          {'storage_path': 'b.jpg', 'sort_order': 1, 'is_cover': true},
        ],
      },
      'trip_departures': {
        'id': 'd1',
        'trip_id': 't1',
        'start_date': '2026-03-01',
        'end_date': '2026-03-03',
        'price_per_seat': 1000,
        'total_seats': 20,
      },
      'booking_travelers': [
        {'id': 'p1', 'booking_id': 'b1', 'full_name': 'Asha Rao', 'age': 29},
      ],
      'booking_status_history': [
        {
          'id': 'h2',
          'booking_id': 'b1',
          'to_status': 'confirmed',
          'created_at': '2026-01-02T00:00:00Z',
        },
        {
          'id': 'h1',
          'booking_id': 'b1',
          'to_status': 'pending',
          'created_at': '2026-01-01T00:00:00Z',
        },
      ],
      'payments': [
        {
          'id': 'pay1',
          'booking_id': 'b1',
          'user_id': 'u1',
          'gateway': 'razorpay',
          'gateway_order_id': 'order_1',
          'gateway_payment_id': null,
          'amount': 1995,
          'currency': 'INR',
          'status': 'paid',
          'created_at': '2026-01-02T00:00:00Z',
        },
      ],
    }, imageUrl: (path) => 'https://cdn.test/$path');

    expect(bundle.booking.bookingReference, 'SN-ABC123');
    expect(bundle.tripTitle, 'Hampi Weekend');
    expect(bundle.tripCoverUrl, 'https://cdn.test/b.jpg');
    expect(bundle.formattedDates, '1 Mar 2026 – 3 Mar 2026');
    expect(bundle.travelers.single.fullName, 'Asha Rao');
    expect(bundle.statusHistory.map((h) => h.id), ['h1', 'h2']);
    expect(bundle.payments.single.gatewayOrderId, 'order_1');
  });

  test('tolerates missing relations', () {
    final bundle = BookingDetailBundle.fromJson(row());
    expect(bundle.tripTitle, 'Trip unavailable');
    expect(bundle.tripCoverUrl, isNull);
    expect(bundle.departure, isNull);
    expect(bundle.travelers, isEmpty);
    expect(bundle.statusHistory, isEmpty);
    expect(bundle.payments, isEmpty);
  });
}
