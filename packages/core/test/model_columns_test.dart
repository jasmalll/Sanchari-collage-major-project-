import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

void main() {
  test('Booking uses the database columns', () {
    final json = <String, dynamic>{
      'id': 'x',
      'booking_reference': 'x',
      'user_id': 'x',
      'trip_id': 'x',
      'departure_id': 'x',
      'organizer_id': 'x',
      'seats_count': 2,
      'unit_price': 100,
      'subtotal_amount': 100,
      'discount_amount': 100,
      'tax_amount': 100,
      'total_amount': 100,
      'currency': 'x',
      'coupon_id': 'x',
      'status': 'x',
      'hold_expires_at': '2026-01-01T00:00:00.000Z',
      'idempotency_key': 'x',
      'cancellation_reason': 'x',
      'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z',
    };
    expect(Booking.fromJson(json).toJson(), json);
  });

  test('BookingTraveler uses the database columns', () {
    final json = <String, dynamic>{
      'id': 'x',
      'booking_id': 'x',
      'full_name': 'x',
      'age': 30,
      'gender': 'x',
      'phone': 'x',
      'emergency_contact': 'x',
      'id_document_path': 'x',
    };
    expect(BookingTraveler.fromJson(json).toJson(), json);
  });

  test('BookingStatusHistory uses the database columns', () {
    final json = <String, dynamic>{
      'id': 'x',
      'booking_id': 'x',
      'from_status': 'x',
      'to_status': 'x',
      'changed_by': 'x',
      'remarks': 'x',
      'created_at': '2026-01-01T00:00:00.000Z',
    };
    expect(BookingStatusHistory.fromJson(json).toJson(), json);
  });

  test('Complaint uses the database columns', () {
    final json = <String, dynamic>{
      'id': 'x',
      'user_id': 'x',
      'booking_id': 'x',
      'subject': 'x',
      'description': 'x',
      'status': 'x',
      'assigned_admin_id': 'x',
      'resolution_notes': 'x',
      'created_at': '2026-01-01T00:00:00.000Z',
      'updated_at': '2026-01-01T00:00:00.000Z',
    };
    expect(Complaint.fromJson(json).toJson(), json);
  });

  test('AppNotification uses the database columns', () {
    final json = <String, dynamic>{
      'id': 'x',
      'user_id': 'x',
      'title': 'x',
      'body': 'x',
      'type': 'x',
      'data': <String, dynamic>{'k': 'v'},
      'is_read': true,
      'created_at': '2026-01-01T00:00:00.000Z',
    };
    expect(AppNotification.fromJson(json).toJson(), json);
  });
}
