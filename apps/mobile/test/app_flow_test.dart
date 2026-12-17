import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_mobile/app.dart';
import 'package:sanchari_mobile/router/app_router.dart';
import 'package:sanchari_mobile/router/routes.dart';
import 'package:sanchari_mobile/services/document_picker.dart';

import 'test_helpers.dart';

Future<void> pumpApp(WidgetTester t, List<Override> overrides) async {
  await t.pumpWidget(ProviderScope(overrides: overrides, child: const SanchariApp()));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('shows setup screen instead of crashing without Supabase keys', (t) async {
    await t.pumpWidget(
      const ProviderScope(child: SanchariApp(setupError: 'Missing required configuration: SUPABASE_URL')),
    );
    expect(find.text('Setup required'), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL'), findsWidgets);
  });

  testWidgets('unauthenticated user lands on onboarding, then login', (t) async {
    await pumpApp(t, signedOut());
    expect(find.text('Your Next Adventure Awaits!'), findsOneWidget);

    await t.tap(find.text('Get Started'));
    await t.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('unauthenticated user cannot open protected routes', (t) async {
    await pumpApp(t, signedOut());
    final container = ProviderScope.containerOf(t.element(find.byType(SanchariApp)));
    container.read(routerProvider).go(Routes.profile);
    await t.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    container.read(routerProvider).go(Routes.organizer);
    await t.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('suspended user is blocked on the suspended screen', (t) async {
    await pumpApp(t, signedIn(status: 'suspended'));
    expect(find.text('Account suspended'), findsOneWidget);

    final container = ProviderScope.containerOf(t.element(find.byType(SanchariApp)));
    container.read(routerProvider).go(Routes.home);
    await t.pumpAndSettle();
    expect(find.text('Account suspended'), findsOneWidget);
  });

  testWidgets('active traveler reaches the traveler shell', (t) async {
    await pumpApp(t, signedIn());
    expect(find.text('Featured trips'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
  });

  testWidgets('traveler is redirected from organizer portal to KYC onboarding', (t) async {
    await pumpApp(t, signedIn());
    final container = ProviderScope.containerOf(t.element(find.byType(SanchariApp)));
    container.read(routerProvider).go(Routes.organizer);
    await t.pumpAndSettle();
    expect(find.text('Become an Organizer'), findsWidgets);
    expect(find.text('Business details'), findsOneWidget);
  });

  testWidgets('login form validates before calling Supabase', (t) async {
    await pumpApp(t, signedOut());
    await t.tap(find.text('Get Started'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Sign in'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sign in'));
    await t.pump();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  test('document picker maps extensions to content types', () {
    expect(FilePickerDocumentPicker.contentTypeFor('a.PDF'), 'application/pdf');
    expect(FilePickerDocumentPicker.contentTypeFor('a.jpeg'), 'image/jpeg');
    expect(FilePickerDocumentPicker.contentTypeFor('a.png'), 'image/png');
    expect(FilePickerDocumentPicker.contentTypeFor('a.exe'), isNull);
    expect(FilePickerDocumentPicker.contentTypeFor('noext'), isNull);
  });
}
