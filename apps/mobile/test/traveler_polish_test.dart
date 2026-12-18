import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/notifications_screen.dart';
import 'package:sanchari_mobile/screens/profile/traveler_profile_screen.dart';
import 'package:sanchari_mobile/screens/traveler_home_screen.dart';
import 'package:sanchari_mobile/screens/trip_detail_screen.dart';
import 'package:sanchari_mobile/screens/trip_explore_screen.dart';
import 'package:sanchari_mobile/screens/wishlist_screen.dart';
import 'package:sanchari_mobile/widgets/trip_card.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import 'test_helpers.dart';

// Built once: a fresh ThemeData per pump would start a theme animation.
final _light = AppTheme.light();
final _dark = AppTheme.dark();

class _FakeTripRepo implements TripRepository {
  @override
  String imageUrl(String path) => path;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const tripJson = <String, dynamic>{
  'id': 't',
  'organizer_id': 'o',
  'title': 'Munnar Escape',
  'destination': 'Munnar',
  'duration_days': 3,
  'base_price': 4500,
  'avg_rating': 4.5,
  'review_count': 12,
};

class _Repo implements NotificationRepository {
  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async => [];
  @override
  Future<void> markAsRead(String id) async {}
  @override
  Future<void> markAllAsRead(String userId) async {}
}

Future<void> pumpScreen(
  WidgetTester t,
  Widget screen,
  List<Override> overrides, {
  Size size = const Size(390, 844),
  ThemeData? theme,
  bool reduceMotion = false,
  bool settle = true,
}) async {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(ProviderScope(
    overrides: [
      currentAuthUserProvider.overrideWithValue(fakeUser()),
      currentUserProfileProvider.overrideWith((ref) => Stream<UserProfile?>.value(
          const UserProfile(id: 'user-1', fullName: 'Asha Rao', email: 'asha@example.com'))),
      currentOrganizerProfileProvider.overrideWith((ref) => Stream<OrganizerProfile?>.value(null)),
      wishlistRepositoryProvider.overrideWithValue(FakeWishlist()),
      notificationRepositoryProvider.overrideWithValue(_Repo()),
      tripRepositoryProvider.overrideWithValue(_FakeTripRepo()),
      ...overrides,
    ],
    child: MaterialApp(
      theme: theme ?? _light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: app!,
      ),
      home: screen,
    ),
  ));
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump();
  }
}

TripDetailBundle detailBundle() => TripDetailBundle.fromJson({
      ...tripJson,
      'trip_itinerary': [
        {'id': 'i', 'trip_id': 't', 'day_number': 1, 'title': 'Tea gardens'},
      ],
      'trip_images': [
        {'id': 'a', 'trip_id': 't', 'storage_path': 'https://example.invalid/a.jpg', 'is_cover': true, 'sort_order': 0},
        {'id': 'b', 'trip_id': 't', 'storage_path': 'https://example.invalid/b.jpg', 'is_cover': false, 'sort_order': 1},
      ],
      'trip_departures': [
        {'id': 'd', 'trip_id': 't', 'start_date': '2030-01-01', 'price_per_seat': 5000, 'total_seats': 10, 'booked_seats': 9},
      ],
    }, DateTime(2026));

bool isTabular(WidgetTester t, Finder f) {
  final style = t.widget<Text>(f.first).style;
  return style?.fontFeatures?.contains(const FontFeature.tabularFigures()) ?? false;
}

void main() {
  group('loading shows skeletons, not bare spinners', () {
    testWidgets('home', (t) async {
      final never = Completer<List<Trip>>();
      await pumpScreen(t, const TravelerHomeScreen(),
          [featuredTripsProvider.overrideWith((ref) => never.future)], settle: false);
      expect(find.byType(SanchariShimmerSkeleton), findsOneWidget);
      expect(find.byType(SanchariTripCardSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('explore', (t) async {
      final never = Completer<ExploreState>();
      await pumpScreen(t, const TripExploreScreen(),
          [tripExploreProvider.overrideWith(() => _PendingExplore(never.future))], settle: false);
      expect(find.byType(SanchariTripCardSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('wishlist', (t) async {
      final never = Completer<List<Trip>>();
      await pumpScreen(t, const WishlistScreen(),
          [myWishlistProvider.overrideWith((ref) => never.future)], settle: false);
      expect(find.byType(SanchariTripCardSkeleton), findsWidgets);
    });

    testWidgets('notifications', (t) async {
      final never = Completer<List<AppNotification>>();
      await pumpScreen(t, const NotificationsScreen(),
          [notificationsProvider.overrideWith((ref) => never.future)], settle: false);
      expect(find.byType(SanchariTileSkeleton), findsWidgets);
    });

    testWidgets('trip detail', (t) async {
      final never = Completer<TripDetailBundle>();
      await pumpScreen(t, const TripDetailScreen(tripId: 't'),
          [tripDetailProvider.overrideWith((ref, id) => never.future)], settle: false);
      expect(find.byType(SanchariDetailSkeleton), findsOneWidget);
      expect(find.text('Book Now'), findsNothing);
    });

    testWidgets('profile', (t) async {
      await pumpScreen(t, const TravelerProfileScreen(), [
        currentUserProfileProvider.overrideWith((ref) => const Stream<UserProfile?>.empty()),
      ], settle: false);
      expect(find.byType(SanchariProfileSkeleton), findsOneWidget);
    });
  });

  group('error and offline states offer a retry', () {
    testWidgets('home error retries', (t) async {
      var calls = 0;
      await pumpScreen(t, const TravelerHomeScreen(), [
        featuredTripsProvider.overrideWith((ref) async {
          calls++;
          if (calls == 1) throw Exception('boom');
          return [Trip.fromJson(tripJson)];
        }),
      ]);
      expect(find.text('Could not load trips.'), findsOneWidget);
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.text('Munnar Escape'), findsOneWidget);
    });

    testWidgets('offline failure shows the offline panel', (t) async {
      await pumpScreen(t, const WishlistScreen(), [
        myWishlistProvider.overrideWith(
            (ref) async => throw const SanchariFailure('No internet', kind: SanchariFailureKind.offline)),
      ]);
      expect(find.text('You are offline'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('notifications error retries', (t) async {
      await pumpScreen(t, const NotificationsScreen(), [
        notificationsProvider.overrideWith((ref) async => throw Exception('boom')),
      ]);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('trip card', () {
    testWidgets('shows rating and price with tabular figures, 48dp heart', (t) async {
      final unsaved = Trip.fromJson({...tripJson, 'id': 'x'});
      await pumpScreen(t, Scaffold(body: TripCard(unsaved)), []);
      expect(find.text('4.5'), findsOneWidget);
      expect(isTabular(t, find.text('4.5')), isTrue);
      expect(find.textContaining('₹4,500'), findsOneWidget);
      expect(find.byTooltip('Save to wishlist'), findsOneWidget);
      final size = t.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('long titles and narrow screens do not overflow', (t) async {
      final long = Trip.fromJson({
        ...tripJson,
        'title': 'An extraordinarily long trip title that must wrap or ellipsize safely',
        'destination': 'A very long destination name, Somewhere, Far Away',
      });
      await pumpScreen(t, Scaffold(body: ListView(children: [TripCard(long)])), [],
          size: const Size(320, 640));
      expect(t.takeException(), isNull);
    });

    testWidgets('a saved trip offers to remove it from the wishlist', (t) async {
      await pumpScreen(t, Scaffold(body: TripCard(Trip.fromJson(tripJson))), []);
      expect(find.byTooltip('Remove from wishlist'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });

  group('screens', () {
    testWidgets('home has a labelled notifications button', (t) async {
      await pumpScreen(t, const TravelerHomeScreen(), [
        featuredTripsProvider.overrideWith((ref) async => [Trip.fromJson(tripJson)]),
        unreadNotificationCountProvider.overrideWithValue(3),
      ]);
      expect(find.byTooltip('Notifications'), findsOneWidget);
      expect(find.text('Munnar Escape'), findsOneWidget);
    });

    testWidgets('explore filter badge, chips and clear action', (t) async {
      await pumpScreen(t, const TripExploreScreen(), [
        tripFilterProvider.overrideWith((ref) => const TripSearchFilter(destination: 'Goa', minPrice: 1000)),
        tripExploreProvider.overrideWith(() => _PendingExplore(Future.value(const ExploreState([])))),
      ]);
      expect(find.byTooltip('Filters, 2 applied'), findsOneWidget);
      expect(find.text('Goa'), findsOneWidget);
      expect(find.text('Min ₹1,000'), findsOneWidget);
      expect(find.text('No matching trips'), findsOneWidget);
      await t.tap(find.text('Clear filters'));
      await t.pumpAndSettle();
      expect(find.byTooltip('Filters'), findsOneWidget);
      expect(find.text('Goa'), findsNothing);
    });

    testWidgets('detail shows photo counter, tabular seats and price bar', (t) async {
      await pumpScreen(t, const TripDetailScreen(tripId: 't'),
          [tripDetailProvider.overrideWith((ref, id) async => detailBundle())], size: const Size(390, 1800));
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('1 seat available'), findsOneWidget);
      expect(isTabular(t, find.text('1 seat available')), isTrue);
      expect(find.text('Per seat'), findsOneWidget);
      expect(find.text('Book Now'), findsOneWidget);
      expect(find.text('(12 reviews)'), findsOneWidget);
    });

    testWidgets('detail with no open seats disables booking and explains why', (t) async {
      final sold = TripDetailBundle.fromJson({
        ...tripJson,
        'trip_departures': [
          {'id': 'd', 'trip_id': 't', 'start_date': '2030-01-01', 'price_per_seat': 5000, 'total_seats': 4, 'booked_seats': 4},
        ],
      }, DateTime(2026));
      await pumpScreen(t, const TripDetailScreen(tripId: 't'),
          [tripDetailProvider.overrideWith((ref, id) async => sold)]);
      expect(find.text('No seats available on upcoming departures.'), findsOneWidget);
      final button = t.widget<FilledButton>(find.byWidgetPredicate((w) => w is FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('notifications show a tabular timestamp and mark as read', (t) async {
      var read = false;
      await pumpScreen(t, const NotificationsScreen(), [
        notificationsProvider.overrideWith((ref) async => [
              AppNotification(
                id: 'n',
                userId: 'u',
                title: 'Booked',
                body: 'Done',
                type: 'booking',
                isRead: read,
                createdAt: DateTime(2026, 1, 5, 14, 30),
              ),
            ]),
        notificationRepositoryProvider.overrideWithValue(_ReadRepo(() => read = true)),
      ]);
      expect(find.byIcon(Icons.luggage_outlined), findsOneWidget);
      expect(find.byKey(const ValueKey('unread-n')), findsOneWidget);
      await t.tap(find.text('Booked'));
      await t.pumpAndSettle();
      expect(read, isTrue);
      expect(find.byKey(const ValueKey('unread-n')), findsNothing);
    });

    testWidgets('profile renders sections with a stable layout', (t) async {
      await pumpScreen(t, const TravelerProfileScreen(), [],
          size: const Size(320, 900));
      expect(find.text('Personal details'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Asha Rao'), findsWidgets);
      expect(t.takeException(), isNull);
    });
  });

  group('reduced motion and dark mode', () {
    testWidgets('lists render fully and settle at once with reduced motion', (t) async {
      await pumpScreen(
        t,
        const WishlistScreen(),
        [myWishlistProvider.overrideWith((ref) async => [Trip.fromJson(tripJson)])],
        reduceMotion: true,
      );
      expect(find.text('Munnar Escape'), findsOneWidget);
      expect(find.text('1 saved trip'), findsOneWidget);
      expect(t.hasRunningAnimations, isFalse);
    });

    for (final theme in [_light, _dark]) {
      testWidgets('home and profile build in ${theme.brightness.name} mode', (t) async {
        await pumpScreen(t, const TravelerHomeScreen(), [
          featuredTripsProvider.overrideWith((ref) async => [Trip.fromJson(tripJson)]),
        ], theme: theme, size: const Size(320, 640));
        expect(find.text('Munnar Escape'), findsOneWidget);
        expect(t.takeException(), isNull);
        await pumpScreen(t, const TravelerProfileScreen(), [], theme: theme, size: const Size(320, 900));
        expect(find.text('Personal details'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('wide screens keep content in a readable column', (t) async {
      await pumpScreen(t, const WishlistScreen(),
          [myWishlistProvider.overrideWith((ref) async => [Trip.fromJson(tripJson)])],
          size: const Size(1200, 800), reduceMotion: true);
      expect(t.getSize(find.byType(TripCard)).width, lessThanOrEqualTo(640));
    });

    testWidgets('home search entry navigates to explore', (t) async {
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const TravelerHomeScreen()),
        GoRoute(path: '/explore', builder: (_, _) => const Text('explore page')),
      ]);
      t.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(
        overrides: [
          currentAuthUserProvider.overrideWithValue(fakeUser()),
          currentUserProfileProvider.overrideWith((ref) => Stream<UserProfile?>.value(null)),
          featuredTripsProvider.overrideWith((ref) async => <Trip>[]),
          notificationsProvider.overrideWith((ref) async => <AppNotification>[]),
        ],
        child: MaterialApp.router(routerConfig: router),
      ));
      await t.pumpAndSettle();
      await t.tap(find.text('Search trips and destinations'));
      await t.pumpAndSettle();
      expect(find.text('explore page'), findsOneWidget);
    });
  });
}

class _PendingExplore extends TripExploreNotifier {
  _PendingExplore(this._result);
  final Future<ExploreState> _result;

  @override
  Future<ExploreState> build() => _result;
}

class _ReadRepo implements NotificationRepository {
  _ReadRepo(this.onRead);
  final void Function() onRead;

  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async => [];
  @override
  Future<void> markAsRead(String id) async => onRead();
  @override
  Future<void> markAllAsRead(String userId) async => onRead();
}
