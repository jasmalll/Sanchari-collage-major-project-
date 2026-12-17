import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/trip_booking_screen.dart';

Future<void> pump(WidgetTester t) async {
  t.view
    ..physicalSize = const Size(800, 3000)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final bundle = TripDetailBundle.fromJson({
    'id': 't',
    'organizer_id': 'o',
    'title': 'Munnar Escape',
    'destination': 'Munnar',
    'base_price': 4500,
    'trip_departures': [
      {
        'id': 'd',
        'trip_id': 't',
        'start_date': '2030-01-01',
        'price_per_seat': 5000,
        'total_seats': 3,
        'booked_seats': 1,
      },
    ],
  }, DateTime(2026));
  await t.pumpWidget(ProviderScope(
    overrides: [
      tripDetailProvider.overrideWith((ref, id) async => bundle),
    ],
    child: const MaterialApp(
        home: TripBookingScreen(tripId: 't', departureId: 'd')),
  ));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('adding seats adds forms, updates fare and stops at the limit',
      (t) async {
    await pump(t);
    expect(find.text('Traveler 1'), findsOneWidget);
    expect(find.text('Traveler 2'), findsNothing);
    expect(find.text('₹5,250'), findsOneWidget);

    await t.tap(find.byTooltip('Add a seat'));
    await t.pumpAndSettle();
    expect(find.text('Traveler 2'), findsOneWidget);
    expect(find.text('₹500'), findsOneWidget);
    expect(find.text('₹10,500'), findsOneWidget);

    await t.tap(find.byTooltip('Add a seat'));
    await t.pumpAndSettle();
    expect(find.text('Traveler 3'), findsNothing);
  });

  testWidgets('locking seats with an empty form shows errors', (t) async {
    await pump(t);
    await t.tap(find.text('Lock Seats & Continue'));
    await t.pumpAndSettle();
    expect(find.text('Full name is required'), findsOneWidget);
    expect(find.text('Enter an age from 1 to 120'), findsOneWidget);
    expect(find.text('Select a gender'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);
  });
}
