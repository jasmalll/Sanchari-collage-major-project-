import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:sanchari_mobile/router/redirect.dart';
import 'package:sanchari_mobile/router/routes.dart';

RouteGuardState state({
  bool signedIn = true,
  bool verified = true,
  AsyncValue<UserProfile?> profile = const AsyncData<UserProfile?>(null),
  bool onboardingSeen = false,
  bool recovery = false,
}) =>
    RouteGuardState(
      signedIn: signedIn,
      emailVerified: verified,
      profile: profile,
      onboardingSeen: onboardingSeen,
      passwordRecovery: recovery,
    );

AsyncValue<UserProfile?> profile({String role = 'traveler', String status = 'active'}) =>
    AsyncData<UserProfile?>(UserProfile(id: 'u', role: role, status: status));

void main() {
  group('signed out', () {
    test('splash goes to onboarding, then login once seen', () {
      expect(resolveRedirect(Routes.splash, state(signedIn: false)), Routes.onboarding);
      expect(
        resolveRedirect(Routes.splash, state(signedIn: false, onboardingSeen: true)),
        Routes.login,
      );
    });

    test('protected routes redirect to login', () {
      for (final path in [Routes.home, Routes.profile, Routes.organizer, Routes.suspended]) {
        expect(resolveRedirect(path, state(signedIn: false)), Routes.login, reason: path);
      }
    });

    test('public routes are reachable', () {
      for (final path in [Routes.login, Routes.register, Routes.forgotPassword, Routes.verifyEmail]) {
        expect(resolveRedirect(path, state(signedIn: false)), isNull, reason: path);
      }
    });
  });

  group('signed in', () {
    test('waits on splash while the profile loads or is missing', () {
      expect(
        resolveRedirect(Routes.home, state(profile: const AsyncLoading<UserProfile?>())),
        Routes.splash,
      );
      expect(resolveRedirect(Routes.splash, state(profile: const AsyncLoading<UserProfile?>())), isNull);
      expect(resolveRedirect(Routes.home, state()), Routes.splash);
    });

    test('suspended users are confined to the suspended screen', () {
      final s = state(profile: profile(status: 'suspended'));
      expect(resolveRedirect(Routes.home, s), Routes.suspended);
      expect(resolveRedirect(Routes.organizer, s), Routes.suspended);
      expect(resolveRedirect(Routes.suspended, s), isNull);
    });

    test('reinstated users leave the suspended screen', () {
      expect(resolveRedirect(Routes.suspended, state(profile: profile())), Routes.home);
    });

    test('unverified email is sent to verification', () {
      expect(resolveRedirect(Routes.home, state(verified: false, profile: profile())), Routes.verifyEmail);
    });

    test('auth screens bounce to the role home', () {
      expect(resolveRedirect(Routes.login, state(profile: profile())), Routes.home);
      expect(resolveRedirect(Routes.splash, state(profile: profile(role: 'organizer'))), Routes.organizer);
    });

    test('non-organizers cannot enter the organizer portal', () {
      expect(resolveRedirect(Routes.organizer, state(profile: profile())), Routes.becomeOrganizer);
      expect(resolveRedirect(Routes.organizer, state(profile: profile(role: 'organizer'))), isNull);
    });

    test('password recovery forces the reset screen', () {
      expect(resolveRedirect(Routes.home, state(profile: profile(), recovery: true)), Routes.resetPassword);
      expect(resolveRedirect(Routes.resetPassword, state(profile: profile(), recovery: true)), isNull);
    });
  });
}
