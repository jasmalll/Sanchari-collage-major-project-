import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/booking_history_screen.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

Widget app(Future<List<BookingSummaryItem>> Function() load) => ProviderScope(
      overrides: [myBookingsProvider.overrideWith((ref) => load())],
      child: const MaterialApp(home: BookingHistoryScreen()),
    );

BookingSummaryItem item(String status) => BookingSummaryItem.fromJson({
      'id': status,
      'booking_reference': 'SN-$status',
      'status': status,
      'seats_count': 2,
      'total_amount': 100,
    });

void main() {
  testWidgets('loading', (tester) async {
    final never = Completer<List<BookingSummaryItem>>();
    await tester.pumpWidget(app(() => never.future));
    expect(find.byType(SanchariShimmerSkeleton), findsOneWidget);
  });

  testWidgets('empty', (tester) async {
    await tester.pumpWidget(app(() async => []));
    await tester.pumpAndSettle();
    expect(find.text('No bookings here'), findsOneWidget);
  });

  testWidgets('card labels the amount by status', (tester) async {
    await tester.pumpWidget(app(() async => [item('confirmed')]));
    await tester.pumpAndSettle();
    expect(find.text('Total paid'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('card shows a fallback thumbnail without a cover', (tester) async {
    await tester.pumpWidget(app(() async => [item('confirmed')]));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cover-fallback')), findsOneWidget);
  });

  testWidgets('card falls back when the thumbnail fails to load', (tester) async {
    final withCover = BookingSummaryItem.fromJson({
      'id': 'c',
      'booking_reference': 'SN-c',
      'status': 'confirmed',
      'seats_count': 1,
      'total_amount': 100,
      'trips': {
        'title': 'Hampi',
        'destination': 'Hampi',
        'trip_images': [
          {'storage_path': 'https://example.invalid/c.jpg', 'is_cover': true},
        ],
      },
    });
    expect(withCover.coverImageUrl, 'https://example.invalid/c.jpg');
    await tester.pumpWidget(app(() async => [withCover]));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cover-fallback')), findsOneWidget);
    expect(find.text('Hampi'), findsNWidgets(2));
  });

  testWidgets('tabs filter by status', (tester) async {
    await tester.pumpWidget(
        app(() async => [item('confirmed'), item('cancelled')]));
    await tester.pumpAndSettle();
    expect(find.text('SN-confirmed'), findsOneWidget);
    expect(find.text('SN-cancelled'), findsNothing);
    await tester.tap(find.text('Cancelled (1)'));
    await tester.pumpAndSettle();
    expect(find.text('SN-cancelled'), findsOneWidget);
  });

  testWidgets('tapping a card opens its detail route', (tester) async {
    final router = GoRouter(
      initialLocation: '/bookings',
      routes: [
        GoRoute(
          path: '/bookings',
          builder: (_, _) => const BookingHistoryScreen(),
          routes: [
            GoRoute(
              path: ':bookingId',
              builder: (_, s) => Text('detail ${s.pathParameters['bookingId']}'),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        myBookingsProvider.overrideWith((ref) async => [item('confirmed')]),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SN-confirmed'));
    await tester.pumpAndSettle();
    expect(find.text('detail confirmed'), findsOneWidget);
  });
}
