import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('tabs filter by status', (tester) async {
    await tester.pumpWidget(
        app(() async => [item('confirmed'), item('cancelled')]));
    await tester.pumpAndSettle();
    expect(find.text('SN-confirmed'), findsOneWidget);
    expect(find.text('SN-cancelled'), findsNothing);
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('SN-cancelled'), findsOneWidget);
  });
}
