import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/booking_detail_screen.dart';
import 'package:sanchari_mobile/widgets/booking_detail_widgets.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

import 'test_helpers.dart';

BookingDetailBundle bundle({
  String status = 'confirmed',
  Duration? hold,
  num discount = 0,
  List<Map<String, dynamic>> history = const [],
  List<Map<String, dynamic>> travelers = const [],
  List<Map<String, dynamic>>? images,
}) =>
    BookingDetailBundle.fromJson({
      'id': 'b1',
      'booking_reference': 'TF-ABC123',
      'user_id': 'user-1',
      'trip_id': 't1',
      'departure_id': 'd1',
      'organizer_id': 'o1',
      'seats_count': 2,
      'unit_price': 1000,
      'subtotal_amount': 2000,
      'discount_amount': discount,
      'tax_amount': 95,
      'total_amount': 2095,
      'currency': 'INR',
      'status': status,
      if (hold != null)
        'hold_expires_at': DateTime.now().add(hold).toIso8601String(),
      'created_at': '2026-01-01T00:00:00Z',
      'updated_at': '2026-01-02T00:00:00Z',
      'trips': {
        'title': 'Hampi Weekend',
        'destination': 'Hampi',
        if (images != null) 'trip_images': images,
      },
      'booking_travelers': travelers,
      'booking_status_history': history,
    });

Map<String, dynamic> step(String id, String to, String at) => {
      'id': id,
      'booking_id': 'b1',
      'to_status': to,
      'created_at': at,
    };

Map<String, dynamic> traveler(
  String id,
  String name, {
  int? age,
  String? gender,
  String? phone,
}) =>
    {
      'id': id,
      'booking_id': 'b1',
      'full_name': name,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (phone != null) 'phone': phone,
    };

Widget app(BookingDetailBundle data, {ThemeData? theme}) => ProviderScope(
      overrides: [
        ...signedIn(),
        bookingDetailProvider.overrideWith((ref, id) async => data),
      ],
      child: MaterialApp(
        theme: theme,
        home: const BookingDetailScreen(bookingId: 'b1'),
      ),
    );

Future<void> open(WidgetTester tester, BookingDetailBundle data,
    {ThemeData? theme}) async {
  await tester.pumpWidget(app(data, theme: theme));
  await tester.pumpAndSettle();
}

void main() {
  group('status timeline', () {
    testWidgets('joins nodes with a rail and uses semantic icons',
        (tester) async {
      await open(
        tester,
        bundle(
          status: 'confirmed',
          history: [
            step('h1', 'pending_payment', '2026-01-01T10:00:00Z'),
            step('h2', 'confirmed', '2026-01-01T10:05:00Z'),
            step('h3', 'cancelled', '2026-01-02T09:00:00Z'),
          ],
        ),
      );
      expect(find.byKey(const ValueKey('timeline-rail-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('timeline-rail-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('timeline-rail-2')), findsNothing);

      Finder icon(IconData data) => find.descendant(
          of: find.byType(BookingTimelineCard), matching: find.byIcon(data));
      expect(icon(Icons.hourglass_top), findsOneWidget);
      expect(icon(Icons.check_circle), findsOneWidget);
      expect(icon(Icons.cancel_outlined), findsOneWidget);

      final amber = tester.widget<Icon>(icon(Icons.hourglass_top)).color;
      final emerald = tester.widget<Icon>(icon(Icons.check_circle)).color;
      final red = tester.widget<Icon>(icon(Icons.cancel_outlined)).color;
      expect(amber, AppColors.warning);
      expect(emerald, AppColors.success);
      expect(red, AppColors.error);
    });

    testWidgets('a single step has no rail', (tester) async {
      await open(tester, bundle(status: 'expired'));
      expect(find.byKey(const ValueKey('timeline-rail-0')), findsNothing);
      expect(
        find.descendant(
            of: find.byType(BookingTimelineCard),
            matching: find.byIcon(Icons.timer_off_outlined)),
        findsOneWidget,
      );
    });
  });

  group('travelers', () {
    testWidgets('one card, capitalised gender, age pill and phone',
        (tester) async {
      await open(
        tester,
        bundle(travelers: [
          traveler('p1', 'Asha Rao',
              age: 25, gender: 'female', phone: '+91 98765 43210'),
          traveler('p2', 'Ravi Kumar', age: 31, gender: 'male'),
          traveler('p3', 'Kiran Das', age: 1, gender: 'other'),
        ]),
      );
      final card = find.byType(BookingTravelersCard);
      Finder inCard(Finder f) => find.descendant(of: card, matching: f);
      expect(inCard(find.byType(Card)), findsOneWidget);
      expect(inCard(find.text('Female')), findsOneWidget);
      expect(inCard(find.text('Male')), findsOneWidget);
      expect(inCard(find.text('Other')), findsOneWidget);
      expect(inCard(find.text('25 yrs')), findsOneWidget);
      expect(inCard(find.text('31 yrs')), findsOneWidget);
      expect(inCard(find.text('1 yr')), findsOneWidget);
      expect(inCard(find.text('+91 98765 43210')), findsOneWidget);
      expect(inCard(find.byIcon(Icons.phone_outlined)), findsOneWidget);
      expect(inCard(find.byType(Divider)), findsNWidgets(2));
      for (final initial in ['A', 'R', 'K']) {
        expect(inCard(find.text(initial)), findsOneWidget);
      }
    });

    testWidgets('empty state', (tester) async {
      await open(tester, bundle());
      expect(find.text('No traveler details added.'), findsOneWidget);
    });
  });

  group('price breakdown', () {
    testWidgets('uses tabular figures and shows no discount when zero',
        (tester) async {
      await open(tester, bundle());
      expect(find.text('Discount'), findsNothing);
      expect(find.text('₹1,000 × 2'), findsOneWidget);
      // `₹1,000 × 2` and the subtotal both come to ₹2,000.
      expect(find.text('₹2,000'), findsNWidgets(2));
      expect(find.text('GST (5%)'), findsOneWidget);
      expect(find.text('₹95'), findsOneWidget);
      expect(find.text('₹2,095'), findsOneWidget);
      final total = tester.widget<Text>(find.text('₹2,095'));
      expect(total.style?.fontFeatures,
          contains(const FontFeature.tabularFigures()));
      expect(total.style?.fontWeight, FontWeight.w700);
    });

    testWidgets('discount is green in light and dark', (tester) async {
      await open(tester, bundle(discount: 100));
      expect(find.text('Discount'), findsOneWidget);
      expect(tester.widget<Text>(find.text('−₹100')).style?.color,
          AppColors.success);

      await tester.pumpWidget(const SizedBox());
      await open(tester, bundle(discount: 100), theme: AppTheme.dark());
      expect(tester.widget<Text>(find.text('−₹100')).style?.color,
          AppColors.successDark);
    });
  });

  group('sticky pay bar', () {
    testWidgets('pins Pay Now and the countdown outside the scroll view',
        (tester) async {
      await open(
          tester, bundle(status: 'pending_payment', hold: const Duration(minutes: 10)));
      expect(find.byType(BookingPayBar), findsOneWidget);
      expect(find.text('Pay Now'), findsOneWidget);
      expect(
          find.ancestor(
              of: find.text('Pay Now'),
              matching: find.byType(SingleChildScrollView)),
          findsNothing);
      final countdown =
          tester.widget<Text>(find.byKey(const ValueKey('hold-countdown')));
      expect(countdown.data, matches(RegExp(r'^(09|10):\d\d$')));
      expect(countdown.style?.fontFeatures,
          contains(const FontFeature.tabularFigures()));
    });

    testWidgets('Pay Now opens the payment route', (tester) async {
      final router = GoRouter(
        initialLocation: '/bookings/b1',
        routes: [
          GoRoute(
              path: '/bookings/:id',
              builder: (_, state) =>
                  BookingDetailScreen(bookingId: state.pathParameters['id']!)),
          GoRoute(
              path: '/bookings/:id/pay',
              builder: (_, _) => const Text('payment page')),
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          ...signedIn(),
          bookingDetailProvider.overrideWith((ref, id) async =>
              bundle(status: 'pending_payment', hold: const Duration(minutes: 5))),
        ],
        child: MaterialApp.router(routerConfig: router),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pay Now'));
      await tester.pumpAndSettle();
      expect(find.text('payment page'), findsOneWidget);
    });

    testWidgets('an expired hold shows no bar and no Pay Now', (tester) async {
      await open(
          tester, bundle(status: 'pending_payment', hold: const Duration(minutes: -1)));
      expect(find.byType(BookingPayBar), findsNothing);
      expect(find.text('Pay Now'), findsNothing);
    });

    testWidgets('other statuses show no bar', (tester) async {
      await open(tester, bundle(status: 'confirmed', hold: const Duration(minutes: 5)));
      expect(find.byType(BookingPayBar), findsNothing);
    });

    testWidgets('locks out once the hold runs out on screen', (tester) async {
      await open(
          tester, bundle(status: 'pending_payment', hold: const Duration(seconds: 2)));
      expect(find.text('Pay Now'), findsOneWidget);
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 2300)));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Pay Now'), findsNothing);
      expect(find.text('Seat hold expired'), findsOneWidget);
      expect(find.byKey(const ValueKey('hold-countdown')), findsNothing);
    });
  });

  group('cover', () {
    testWidgets('falls back to a gradient and icon when there is no image',
        (tester) async {
      await open(tester, bundle());
      expect(
        find.descendant(
            of: find.byType(BookingHeroCard),
            matching: find.byKey(const ValueKey('cover-fallback'))),
        findsOneWidget,
      );
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('falls back when the cover fails to load', (tester) async {
      final data = bundle(images: [
        {'storage_path': 'x.jpg', 'image_url': 'https://example.invalid/x.jpg', 'is_cover': true},
      ]);
      expect(data.tripCoverUrl, 'https://example.invalid/x.jpg');
      await open(tester, data);
      expect(find.byKey(const ValueKey('cover-fallback')), findsOneWidget);
    });
  });

  test('formatHoldRemaining pads, never goes negative, adds hours', () {
    expect(formatHoldRemaining(const Duration(minutes: 9, seconds: 5)), '09:05');
    expect(formatHoldRemaining(const Duration(seconds: -4)), '00:00');
    expect(formatHoldRemaining(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03');
  });
}
