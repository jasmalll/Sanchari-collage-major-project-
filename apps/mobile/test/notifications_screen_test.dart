import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/screens/notifications_screen.dart';
import 'package:sanchari_ui/sanchari_ui.dart';

class FakeRepository implements NotificationRepository {
  bool read = false;

  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async => [];

  @override
  Future<void> markAsRead(String id) async => read = true;

  @override
  Future<void> markAllAsRead(String userId) async => read = true;
}

Widget app(Future<List<AppNotification>> Function() load,
        [FakeRepository? repo]) =>
    ProviderScope(
      overrides: [
        notificationsProvider.overrideWith((ref) => load()),
        notificationRepositoryProvider
            .overrideWithValue(repo ?? FakeRepository()),
      ],
      child: const MaterialApp(home: NotificationsScreen()),
    );

AppNotification item(bool read) => AppNotification(
    id: 'n',
    userId: 'u',
    title: 'Booked',
    body: 'Done',
    isRead: read,
    createdAt: DateTime(2026));

void main() {
  testWidgets('loading', (tester) async {
    final never = Completer<List<AppNotification>>();
    await tester.pumpWidget(app(() => never.future));
    expect(find.byType(SanchariShimmerSkeleton), findsOneWidget);
  });

  testWidgets('empty', (tester) async {
    await tester.pumpWidget(app(() async => []));
    await tester.pumpAndSettle();
    expect(find.text('No notifications'), findsOneWidget);
  });

  for (final label in ['Booked', 'Mark all read']) {
    testWidgets('tapping $label clears the unread dot', (tester) async {
      final repo = FakeRepository();
      await tester.pumpWidget(app(() async => [item(repo.read)], repo));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('unread-n')), findsOneWidget);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(repo.read, isTrue);
      expect(find.byKey(const ValueKey('unread-n')), findsNothing);
    });
  }
}
