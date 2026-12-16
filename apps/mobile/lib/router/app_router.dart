import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/account_suspended_screen.dart';
import '../screens/auth/email_verification_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/organizer/organizer_dashboard_screen.dart';
import '../screens/organizer/organizer_onboarding_screen.dart';
import '../screens/profile/account_settings_screen.dart';
import '../screens/profile/traveler_profile_screen.dart';
import '../screens/shell/traveler_shell.dart';
import '../screens/splash_screen.dart';
import 'redirect.dart';
import 'routes.dart';

/// Set once the user has finished/skipped the intro slides this session.
final onboardingSeenProvider = StateProvider<bool>((ref) => false);

/// True between a password-recovery deep link and a successful reset.
final passwordRecoveryProvider = StateProvider<bool>((ref) => false);

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this._ref) {
    void poke(Object? _, Object? __) => notifyListeners();
    _ref
      ..listen(currentAuthUserProvider, poke)
      ..listen(currentUserProfileProvider, poke)
      ..listen(onboardingSeenProvider, poke)
      ..listen(passwordRecoveryProvider, poke);
  }

  final Ref _ref;

  RouteGuardState get state {
    final user = _ref.read(currentAuthUserProvider);
    return RouteGuardState(
      signedIn: user != null,
      emailVerified: user?.emailConfirmedAt != null,
      profile: _ref.read(currentUserProfileProvider),
      onboardingSeen: _ref.read(onboardingSeenProvider),
      passwordRecovery: _ref.read(passwordRecoveryProvider),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  // Password recovery arrives as an auth event, not as a route.
  ref.listen<AsyncValue<AuthState>>(authStateChangesProvider, (_, next) {
    if (next.valueOrNull?.event == AuthChangeEvent.passwordRecovery) {
      ref.read(passwordRecoveryProvider.notifier).state = true;
    }
  });

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(state.matchedLocation, refresh.state),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (_, s) => EmailVerificationScreen(email: s.extra is String ? s.extra as String : null),
      ),
      GoRoute(path: Routes.forgotPassword, builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: Routes.resetPassword, builder: (_, __) => const ResetPasswordScreen()),
      GoRoute(path: Routes.suspended, builder: (_, __) => const AccountSuspendedScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => TravelerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, __) => const TravelerTabPlaceholder(tab: TravelerTab.home)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.explore, builder: (_, __) => const TravelerTabPlaceholder(tab: TravelerTab.explore)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.bookings, builder: (_, __) => const TravelerTabPlaceholder(tab: TravelerTab.bookings)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.wishlist, builder: (_, __) => const TravelerTabPlaceholder(tab: TravelerTab.wishlist)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, __) => const TravelerProfileScreen(),
              routes: [
                GoRoute(path: 'settings', builder: (_, __) => const AccountSettingsScreen()),
              ],
            ),
          ]),
        ],
      ),
      GoRoute(path: Routes.becomeOrganizer, builder: (_, __) => const OrganizerOnboardingScreen()),
      GoRoute(path: Routes.organizer, builder: (_, __) => const OrganizerDashboardScreen()),
    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(child: Text('Page not found')),
    ),
  );
});
