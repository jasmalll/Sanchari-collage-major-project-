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
import '../screens/booking_detail_screen.dart';
import '../screens/booking_history_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/organizer/organizer_dashboard_screen.dart';
import '../screens/organizer/organizer_onboarding_screen.dart';
import '../screens/profile/account_settings_screen.dart';
import '../screens/profile/traveler_profile_screen.dart';
import '../screens/shell/traveler_shell.dart';
import '../screens/splash_screen.dart';
import '../screens/traveler_home_screen.dart';
import '../screens/trip_booking_screen.dart';
import '../screens/trip_detail_screen.dart';
import '../screens/trip_explore_screen.dart';
import '../screens/wishlist_screen.dart';
import 'redirect.dart';
import 'routes.dart';

/// Set once the user has finished/skipped the intro slides this session.
final onboardingSeenProvider = StateProvider<bool>((ref) => false);

/// True between a password-recovery deep link and a successful reset.
final passwordRecoveryProvider = StateProvider<bool>((ref) => false);

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this._ref) {
    _ref
      ..listen(currentAuthUserProvider, (_, _) => notifyListeners())
      ..listen(currentUserProfileProvider, (_, _) => notifyListeners())
      ..listen(onboardingSeenProvider, (_, _) => notifyListeners())
      ..listen(passwordRecoveryProvider, (_, _) => notifyListeners());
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

  final root = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: root,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(state.matchedLocation, refresh.state),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (_, s) => EmailVerificationScreen(email: s.extra is String ? s.extra as String : null),
      ),
      GoRoute(path: Routes.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: Routes.resetPassword, builder: (_, _) => const ResetPasswordScreen()),
      GoRoute(path: Routes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: Routes.suspended, builder: (_, _) => const AccountSuspendedScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => TravelerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, _) => const TravelerHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.explore, builder: (_, _) => const TripExploreScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.bookings,
              builder: (_, _) => const BookingHistoryScreen(),
              routes: [
                GoRoute(
                  path: ':bookingId',
                  parentNavigatorKey: root,
                  builder: (_, s) => BookingDetailScreen(
                      bookingId: s.pathParameters['bookingId']!),
                  routes: [
                    GoRoute(
                      path: 'pay',
                      parentNavigatorKey: root,
                      builder: (_, s) => PaymentScreen(
                          bookingId: s.pathParameters['bookingId']!),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.wishlist, builder: (_, _) => const WishlistScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, _) => const TravelerProfileScreen(),
              routes: [
                GoRoute(path: 'settings', builder: (_, _) => const AccountSettingsScreen()),
              ],
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/trips/:tripId',
        builder: (_, s) => TripDetailScreen(tripId: s.pathParameters['tripId']!),
        routes: [
          GoRoute(
            path: 'book',
            builder: (_, s) => TripBookingScreen(
              tripId: s.pathParameters['tripId']!,
              departureId: s.uri.queryParameters['departureId'],
            ),
          ),
        ],
      ),
      GoRoute(path: Routes.becomeOrganizer, builder: (_, _) => const OrganizerOnboardingScreen()),
      GoRoute(path: Routes.organizer, builder: (_, _) => const OrganizerDashboardScreen()),
    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(child: Text('Page not found')),
    ),
  );
});
