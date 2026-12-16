import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';

import '../screens/admin_dashboard_screen.dart';
import '../screens/admin_login_screen.dart';
import '../screens/admin_mfa_screen.dart';
import '../screens/admin_splash_screen.dart';
import '../screens/admin_unauthorized_screen.dart';
import 'admin_redirect.dart';
import 'admin_routes.dart';

/// True while the login screen is still checking the signed-in user's role.
final adminLoginInProgressProvider = StateProvider<bool>((ref) => false);

/// Message to show on the login screen (e.g. after an unauthorised sign-in).
final adminNoticeProvider = StateProvider<String?>((ref) => null);

class _AdminRefresh extends ChangeNotifier {
  _AdminRefresh(this._ref) {
    void poke(Object? _, Object? __) => notifyListeners();
    _ref
      ..listen(currentAuthUserProvider, poke)
      ..listen(currentUserProfileProvider, poke)
      ..listen(currentAalProvider, poke)
      ..listen(adminLoginInProgressProvider, poke);
  }

  final Ref _ref;

  AdminGuardState get state => AdminGuardState(
        signedIn: _ref.read(currentAuthUserProvider) != null,
        profile: _ref.read(currentUserProfileProvider),
        aal: _ref.read(currentAalProvider),
        loginInProgress: _ref.read(adminLoginInProgressProvider),
      );
}

final adminRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AdminRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AdminRoutes.dashboard,
    refreshListenable: refresh,
    redirect: (context, state) => resolveAdminRedirect(state.matchedLocation, refresh.state),
    routes: [
      GoRoute(path: AdminRoutes.splash, builder: (_, __) => const AdminSplashScreen()),
      GoRoute(path: AdminRoutes.login, builder: (_, __) => const AdminLoginScreen()),
      GoRoute(path: AdminRoutes.mfa, builder: (_, __) => const AdminMfaScreen()),
      GoRoute(path: AdminRoutes.unauthorized, builder: (_, __) => const AdminUnauthorizedScreen()),
      GoRoute(path: AdminRoutes.dashboard, builder: (_, __) => const AdminDashboardScreen()),
    ],
    errorBuilder: (context, state) => const Scaffold(body: Center(child: Text('Page not found'))),
  );
});
