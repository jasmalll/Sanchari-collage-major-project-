import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/booking_detail_screen.dart';

import 'test_helpers.dart';

class FakeBookingRepository implements TravelerBookingRepository {
  String? complaintBookingId;
  String? complaintSubject;

  @override
  Future<List<BookingSummaryItem>> fetchMyBookings(String userId) async => [];

  @override
  Future<BookingDetailBundle> fetchBookingDetail(String bookingId) async =>
      bundle('confirmed');

  @override
  Future<void> submitReview({
    required String tripId,
    required String bookingId,
    required String userId,
    required int rating,
    String? comment,
  }) async {}

  @override
  Future<void> createComplaint({
    required String userId,
    String? bookingId,
    required String subject,
    required String description,
  }) async {
    complaintBookingId = bookingId;
    complaintSubject = subject;
  }
}

BookingDetailBundle bundle(String status) => BookingDetailBundle.fromJson({
      'id': 'b1',
      'booking_reference': 'SN-ABC123',
      'user_id': 'user-1',
      'trip_id': 't1',
      'departure_id': 'd1',
      'organizer_id': 'o1',
      'seats_count': 2,
      'unit_price': 1000,
      'subtotal_amount': 2000,
      'discount_amount': 0,
      'tax_amount': 100,
      'total_amount': 2100,
      'currency': 'INR',
      'status': status,
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-02T00:00:00Z',
      'trips': {'title': 'Hampi Weekend', 'destination': 'Hampi'},
      'booking_travelers': [
        {'id': 'p1', 'booking_id': 'b1', 'full_name': 'Asha Rao'},
      ],
    });

Widget app(String status, [FakeBookingRepository? repo]) => ProviderScope(
      overrides: [
        ...signedIn(),
        travelerBookingRepositoryProvider
            .overrideWithValue(repo ?? FakeBookingRepository()),
        bookingDetailProvider
            .overrideWith((ref, id) async => bundle(status)),
      ],
      child: const MaterialApp(home: BookingDetailScreen(bookingId: 'b1')),
    );

void main() {
  testWidgets('renders booking details', (tester) async {
    await tester.pumpWidget(app('confirmed'));
    await tester.pumpAndSettle();
    expect(find.text('Hampi Weekend'), findsOneWidget);
    expect(find.text('SN-ABC123'), findsOneWidget);
    expect(find.text('Seats: 2'), findsOneWidget);
    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('₹2,100'), findsOneWidget);
    expect(find.text('Discount'), findsNothing);
  });

  testWidgets('review button shows for confirmed', (tester) async {
    await tester.pumpWidget(app('confirmed'));
    await tester.pumpAndSettle();
    expect(find.text('Write a Review'), findsOneWidget);
  });

  testWidgets('review button is hidden for cancelled', (tester) async {
    await tester.pumpWidget(app('cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Write a Review'), findsNothing);
    expect(find.text('Raise Support Issue'), findsOneWidget);
  });

  testWidgets('support sheet sends a complaint', (tester) async {
    final repo = FakeBookingRepository();
    await tester.pumpWidget(app('confirmed', repo));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Raise Support Issue'));
    await tester.tap(find.text('Raise Support Issue'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'), 'Pickup');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'), 'Bus was late');
    await tester.ensureVisible(find.text('Submit issue'));
    await tester.tap(find.text('Submit issue'));
    await tester.pumpAndSettle();
    expect(repo.complaintBookingId, 'b1');
    expect(repo.complaintSubject, 'Pickup');
    expect(find.text('Your support issue was raised.'), findsOneWidget);
  });
}
