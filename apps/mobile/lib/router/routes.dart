abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const verifyEmail = '/verify-email';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const suspended = '/suspended';

  static const home = '/home';
  static const explore = '/explore';
  static const notifications = '/notifications';
  static const bookings = '/bookings';
  static const wishlist = '/wishlist';
  static const profile = '/profile';
  static const settings = '/profile/settings';

  static const becomeOrganizer = '/become-organizer';
  static const organizer = '/organizer';

  /// Reachable while signed out.
  static const publicRoutes = <String>{
    splash,
    onboarding,
    login,
    register,
    verifyEmail,
    forgotPassword,
  };

  /// Pre-login screens a signed-in, active user should never see.
  static const authOnlyRoutes = <String>{
    splash,
    onboarding,
    login,
    register,
    forgotPassword,
    suspended,
  };
}
