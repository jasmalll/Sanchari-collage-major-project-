import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/payment_screen.dart';

BookingDetailBundle bundle(Duration hold) => BookingDetailBundle.fromJson({
      'id': 'b1',
      'booking_reference': 'TF-1',
      'user_id': 'u1',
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
      'status': 'pending_payment',
      'hold_expires_at': DateTime.now().add(hold).toIso8601String(),
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-01T00:00:00Z',
      'trips': {'title': 'Hampi Weekend', 'destination': 'Hampi'},
    });

void main() {
  Future<void> open(WidgetTester tester, Duration hold) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        bookingDetailProvider.overrideWith((ref, id) async => bundle(hold)),
        paymentRepositoryProvider.overrideWithValue(PaymentRepository()),
      ],
      child: const MaterialApp(home: PaymentScreen(bookingId: 'b1')),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('summary then success', (tester) async {
    await open(tester, const Duration(minutes: 10));
    expect(find.text('Hampi Weekend'), findsOneWidget);
    expect(find.text('₹2,100'), findsOneWidget);
    await tap(tester, 'Simulate successful payment');
    expect(find.text('Payment sim_b1'), findsOneWidget);
    expect(find.text('Go Home'), findsOneWidget);
  });

  testWidgets('failure offers retry', (tester) async {
    await open(tester, const Duration(minutes: 10));
    await tap(tester, 'Simulate failed payment');
    expect(find.text('Retry Payment'), findsOneWidget);
  });

  testWidgets('expired hold locks payment', (tester) async {
    await open(tester, const Duration(minutes: -1));
    expect(find.text('Simulate successful payment'), findsNothing);
    expect(find.text('Back to trip'), findsOneWidget);
  });
}
