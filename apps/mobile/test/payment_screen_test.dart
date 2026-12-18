import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/payment_screen.dart';
import 'package:sanchari_mobile/widgets/payment_receipt_card.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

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
    expect(find.byType(PaymentReceiptCard), findsOneWidget);
    expect(find.text('Payment successful'), findsOneWidget);
    expect(find.text('Booking reference'), findsOneWidget);
    expect(find.text('TF-1'), findsOneWidget);
    expect(find.byTooltip('Copy booking reference'), findsOneWidget);
    expect(find.text('Payment reference'), findsOneWidget);
    expect(find.text('sim_b1'), findsOneWidget);
    expect(find.byType(SanchariDashedDivider), findsNWidgets(2));
    final paid = tester.widget<Text>(find.text('₹2,100'));
    expect(paid.style?.fontFeatures,
        contains(const FontFeature.tabularFigures()));
    expect(find.text('View booking'), findsOneWidget);
    expect(find.text('Go Home'), findsOneWidget);
  });

  testWidgets('receipt check icon animates in', (tester) async {
    await open(tester, const Duration(minutes: 10));
    await tester.ensureVisible(find.text('Simulate successful payment'));
    await tester.tap(find.text('Simulate successful payment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final early = tester.widget<Opacity>(find
        .ancestor(
            of: find.byIcon(Icons.check_rounded),
            matching: find.byType(Opacity))
        .first);
    expect(early.opacity, lessThan(1));
    await tester.pumpAndSettle();
    final done = tester.widget<Opacity>(find
        .ancestor(
            of: find.byIcon(Icons.check_rounded),
            matching: find.byType(Opacity))
        .first);
    expect(done.opacity, 1);
  });

  testWidgets('sandbox mode is a labelled banner', (tester) async {
    await open(tester, const Duration(minutes: 10));
    expect(find.byType(SanchariInfoBanner), findsOneWidget);
    expect(find.text('Sandbox / Test Mode'), findsOneWidget);
    expect(find.text('No real money is charged.'), findsOneWidget);
  });

  testWidgets('failure offers retry', (tester) async {
    await open(tester, const Duration(minutes: 10));
    await tap(tester, 'Simulate failed payment');
    expect(find.text('Retry Payment'), findsOneWidget);
    expect(find.text('Payment not completed'), findsOneWidget);
    expect(find.byType(SanchariInfoBanner), findsNWidgets(2));
  });

  testWidgets('expired hold locks payment', (tester) async {
    await open(tester, const Duration(minutes: -1));
    expect(find.text('Simulate successful payment'), findsNothing);
    expect(find.text('Back to trip'), findsOneWidget);
    expect(find.text('Your seat hold has expired. Payment is disabled.'),
        findsOneWidget);
    expect(find.text('Sandbox / Test Mode'), findsNothing);
  });

  testWidgets('summary and receipt render in dark mode', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        bookingDetailProvider
            .overrideWith((ref, id) async => bundle(const Duration(minutes: 10))),
        paymentRepositoryProvider.overrideWithValue(PaymentRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const PaymentScreen(bookingId: 'b1'),
      ),
    ));
    await tester.pumpAndSettle();
    final total = tester.widget<Text>(find.text('₹2,100'));
    expect(total.style?.fontFeatures,
        contains(const FontFeature.tabularFigures()));
    await tester.ensureVisible(find.text('Simulate successful payment'));
    await tester.tap(find.text('Simulate successful payment'));
    await tester.pumpAndSettle();
    expect(tester.widget<Icon>(find.byIcon(Icons.check_rounded)).color,
        AppColors.successDark);
  });
}
