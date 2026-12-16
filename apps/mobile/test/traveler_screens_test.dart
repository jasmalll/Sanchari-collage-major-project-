import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/traveler_home_screen.dart';
import 'package:sanchari_mobile/screens/trip_detail_screen.dart';
import 'package:sanchari_mobile/screens/wishlist_screen.dart';

import 'test_helpers.dart';

const json = <String, dynamic>{
  'id': 't',
  'organizer_id': 'o',
  'title': 'Munnar Escape',
  'destination': 'Munnar',
  'base_price': 4500,
};

Future<void> pump(WidgetTester t, Widget screen, List<Override> extra) async {
  t.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      currentAuthUserProvider.overrideWithValue(fakeUser()),
      currentUserProfileProvider.overrideWith((ref) => Stream<UserProfile?>.value(null)),
      wishlistRepositoryProvider.overrideWithValue(FakeWishlist()),
      ...extra,
    ],
    child: MaterialApp(home: screen),
  ));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('home shows unread badge and trip cards', (t) async {
    await pump(t, const TravelerHomeScreen(), [
      featuredTripsProvider.overrideWith((ref) async => [Trip.fromJson(json)]),
      unreadNotificationCountProvider.overrideWithValue(3),
    ]);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Munnar Escape'), findsOneWidget);
  });

  testWidgets('detail shows itinerary, departures and Book Now', (t) async {
    final bundle = TripDetailBundle.fromJson({
      ...json,
      'trip_itinerary': [
        {'id': 'i', 'trip_id': 't', 'day_number': 1, 'title': 'Tea gardens'},
      ],
      'trip_departures': [
        {'id': 'd', 'trip_id': 't', 'start_date': '2030-01-01', 'price_per_seat': 5000, 'total_seats': 10, 'booked_seats': 4},
      ],
    }, DateTime(2026));
    await pump(t, const TripDetailScreen(tripId: 't'), [
      tripDetailProvider.overrideWith((ref, id) async => bundle),
    ]);
    expect(find.text('Day 1: Tea gardens'), findsOneWidget);
    expect(find.text('6 seats available'), findsOneWidget);
    expect(find.text('Book Now'), findsOneWidget);
  });

  for (final populated in [false, true]) {
    testWidgets('wishlist ${populated ? 'populated' : 'empty'}', (t) async {
      await pump(t, const WishlistScreen(), [
        myWishlistProvider.overrideWith((ref) async => populated ? [Trip.fromJson(json)] : <Trip>[]),
      ]);
      expect(find.text(populated ? 'Munnar Escape' : 'No saved trips'), findsOneWidget);
    });
  }
}
