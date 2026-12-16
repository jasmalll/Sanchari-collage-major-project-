import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanchari_core/sanchari_core.dart';

import 'admin_routes.dart';

class AdminGuardState {
  const AdminGuardState({
    required this.signedIn,
    required this.profile,
    required this.aal,
    this.loginInProgress = false,
  });

  final bool signedIn;
  final AsyncValue<UserProfile?> profile;

  /// `aal1` / `aal2` from the session JWT, or null.
  final String? aal;

  /// True while AdminLoginScreen is still verifying the role after sign-in.
  final bool loginInProgress;
}

/// Admin console guard: authenticated + `role == admin` + `status == active`
/// + MFA assurance level `aal2` before `/dashboard`.
String? resolveAdminRedirect(String location, AdminGuardState s) {
  if (s.loginInProgress) return null;

  if (!s.signedIn) {
    return location == AdminRoutes.login ? null : AdminRoutes.login;
  }

  final profile = s.profile.valueOrNull;
  if (profile == null) {
    // Still loading (or the row is missing / failed to load).
    return location == AdminRoutes.splash ? null : AdminRoutes.splash;
  }

  if (!profile.isAdmin || !profile.isActive) {
    return location == AdminRoutes.unauthorized ? null : AdminRoutes.unauthorized;
  }

  if (s.aal != 'aal2') {
    return location == AdminRoutes.mfa ? null : AdminRoutes.mfa;
  }

  const preAuth = {
    AdminRoutes.splash,
    AdminRoutes.login,
    AdminRoutes.mfa,
    AdminRoutes.unauthorized,
  };
  return preAuth.contains(location) ? AdminRoutes.dashboard : null;
}
