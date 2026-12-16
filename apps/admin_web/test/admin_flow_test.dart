import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_admin/app.dart';
import 'package:sanchari_admin/router/admin_redirect.dart';
import 'package:sanchari_admin/router/admin_router.dart';
import 'package:sanchari_admin/router/admin_routes.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

User _user() => User(
      id: 'admin-1',
      appMetadata: const <String, dynamic>{},
      userMetadata: const <String, dynamic>{},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
      email: 'root@sanchari.in',
    );

UserProfile _profile({String role = 'admin', String status = 'active'}) =>
    UserProfile(id: 'admin-1', fullName: 'Root Admin', email: 'root@sanchari.in', role: role, status: status);

class _FakeAuth implements AuthRepository {
  _FakeAuth();

  int signOutCalls = 0;

  @override
  Future<AuthResponse> signInWithEmail({required String email, required String password}) async =>
      AuthResponse(user: _user());

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfiles implements ProfileRepository {
  _FakeProfiles(this.profile);

  final UserProfile? profile;

  @override
  Future<UserProfile?> fetchProfile(
    String userId, {
    int attempts = 4,
    Duration retryDelay = const Duration(milliseconds: 500),
  }) async =>
      profile;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<Override> _base({User? user, UserProfile? profile, String? aal}) => <Override>[
      authStateChangesProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentAuthUserProvider.overrideWithValue(user),
      currentAalProvider.overrideWithValue(aal),
      currentUserProfileProvider.overrideWith((ref) => Stream<UserProfile?>.value(profile)),
    ];

Future<ProviderContainer> _pump(WidgetTester t, List<Override> overrides) async {
  await t.pumpWidget(ProviderScope(overrides: overrides, child: const AdminApp()));
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byType(AdminApp)));
}

void main() {
  group('resolveAdminRedirect', () {
    AdminGuardState s({
      bool signedIn = true,
      UserProfile? profile,
      String? aal,
      bool inProgress = false,
    }) =>
        AdminGuardState(
          signedIn: signedIn,
          profile: AsyncData<UserProfile?>(profile),
          aal: aal,
          loginInProgress: inProgress,
        );

    test('signed out users go to login', () {
      expect(resolveAdminRedirect(AdminRoutes.dashboard, s(signedIn: false)), AdminRoutes.login);
      expect(resolveAdminRedirect(AdminRoutes.login, s(signedIn: false)), isNull);
    });

    test('profile loading waits on splash', () {
      const loading = AdminGuardState(
        signedIn: true,
        profile: AsyncLoading<UserProfile?>(),
        aal: null,
      );
      expect(resolveAdminRedirect(AdminRoutes.dashboard, loading), AdminRoutes.splash);
    });

    test('non-admin and suspended admin are unauthorized', () {
      expect(
        resolveAdminRedirect(AdminRoutes.dashboard, s(profile: _profile(role: 'traveler'), aal: 'aal2')),
        AdminRoutes.unauthorized,
      );
      expect(
        resolveAdminRedirect(AdminRoutes.dashboard, s(profile: _profile(status: 'suspended'), aal: 'aal2')),
        AdminRoutes.unauthorized,
      );
    });

    test('admin without aal2 must complete MFA', () {
      expect(resolveAdminRedirect(AdminRoutes.dashboard, s(profile: _profile(), aal: 'aal1')), AdminRoutes.mfa);
      expect(resolveAdminRedirect(AdminRoutes.mfa, s(profile: _profile(), aal: 'aal1')), isNull);
    });

    test('admin with aal2 reaches the dashboard', () {
      expect(resolveAdminRedirect(AdminRoutes.dashboard, s(profile: _profile(), aal: 'aal2')), isNull);
      expect(resolveAdminRedirect(AdminRoutes.login, s(profile: _profile(), aal: 'aal2')), AdminRoutes.dashboard);
    });

    test('login screen is left alone while it verifies the role', () {
      expect(resolveAdminRedirect(AdminRoutes.login, s(profile: _profile(role: 'traveler'), inProgress: true)), isNull);
    });
  });

  group('AdminApp', () {
    testWidgets('unauthenticated visitor sees the login screen', (t) async {
      final container = await _pump(t, _base());
      expect(find.text('Admin sign in'), findsOneWidget);
      container.read(adminRouterProvider).go(AdminRoutes.dashboard);
      await t.pumpAndSettle();
      expect(find.text('Admin sign in'), findsOneWidget);
    });

    testWidgets('admin with aal2 sees the dashboard', (t) async {
      await _pump(t, _base(user: _user(), profile: _profile(), aal: 'aal2'));
      expect(find.text('Dashboard is coming soon'), findsOneWidget);
    });

    testWidgets('non-admin sign-in is rejected and signed out immediately', (t) async {
      final auth = _FakeAuth();
      await _pump(t, [
        ..._base(),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(_FakeProfiles(_profile(role: 'traveler'))),
      ]);

      await t.enterText(find.byType(TextFormField).at(0), 'traveler@example.com');
      await t.enterText(find.byType(TextFormField).at(1), 'password123');
      await t.tap(find.text('Sign in'));
      await t.pumpAndSettle();

      expect(auth.signOutCalls, 1);
      expect(find.textContaining('Unauthorized'), findsOneWidget);
      expect(find.text('Dashboard is coming soon'), findsNothing);
    });

    testWidgets('suspended admin sign-in is rejected too', (t) async {
      final auth = _FakeAuth();
      await _pump(t, [
        ..._base(),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(_FakeProfiles(_profile(status: 'suspended'))),
      ]);

      await t.enterText(find.byType(TextFormField).at(0), 'root@sanchari.in');
      await t.enterText(find.byType(TextFormField).at(1), 'password123');
      await t.tap(find.text('Sign in'));
      await t.pumpAndSettle();

      expect(auth.signOutCalls, 1);
      expect(find.textContaining('Unauthorized'), findsOneWidget);
    });
  });
}
