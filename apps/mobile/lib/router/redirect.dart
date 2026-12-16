import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanchari_core/sanchari_core.dart';

import 'routes.dart';

/// Everything the redirect decision needs, as plain data (unit-testable).
class RouteGuardState {
  const RouteGuardState({
    required this.signedIn,
    required this.emailVerified,
    required this.profile,
    required this.onboardingSeen,
    required this.passwordRecovery,
  });

  final bool signedIn;
  final bool emailVerified;
  final AsyncValue<UserProfile?> profile;
  final bool onboardingSeen;
  final bool passwordRecovery;
}

String homeFor(UserProfile profile) =>
    profile.isOrganizer ? Routes.organizer : Routes.home;

/// Returns the path to redirect to, or null to stay on [location].
String? resolveRedirect(String location, RouteGuardState s) {
  // Password-recovery deep link: Supabase signs the user in; force the reset form.
  if (s.passwordRecovery && s.signedIn) {
    return location == Routes.resetPassword ? null : Routes.resetPassword;
  }

  if (!s.signedIn) {
    if (location == Routes.splash) {
      return s.onboardingSeen ? Routes.login : Routes.onboarding;
    }
    return Routes.publicRoutes.contains(location) ? null : Routes.login;
  }

  // Signed in: wait for the profile row before deciding anything role-based.
  final profile = s.profile.valueOrNull;
  if (profile == null) {
    // Loading (first load), error, or the trigger row is still missing.
    return location == Routes.splash ? null : Routes.splash;
  }

  if (profile.isSuspended) {
    return location == Routes.suspended ? null : Routes.suspended;
  }
  if (location == Routes.suspended) return homeFor(profile);

  if (!s.emailVerified) {
    return location == Routes.verifyEmail ? null : Routes.verifyEmail;
  }

  if (Routes.authOnlyRoutes.contains(location) || location == Routes.verifyEmail) {
    return homeFor(profile);
  }

  // Organizer portal is for approved organizers (role flipped server-side).
  if (location.startsWith(Routes.organizer) && !profile.isOrganizer) {
    return Routes.becomeOrganizer;
  }
  return null;
}
