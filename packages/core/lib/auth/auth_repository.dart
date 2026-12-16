import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'sanchari_failure.dart';

/// Thin, error-mapping wrapper around Supabase Auth.
///
/// Every method throws [SanchariFailure] (never raw Supabase exceptions).
class AuthRepository {
  const AuthRepository(this._auth);

  final GoTrueClient _auth;

  User? get currentUser => _auth.currentUser;
  Session? get currentSession => _auth.currentSession;

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    try {
      final response = await _auth.signUp(
        email: email.trim(),
        password: password,
        data: <String, dynamic>{
          'full_name': fullName.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        },
      );
      // Supabase hides duplicate sign-ups behind an empty identities list.
      final identities = response.user?.identities;
      if (identities != null && identities.isEmpty) {
        throw const SanchariFailure(
          'An account with this email already exists.',
          kind: SanchariFailureKind.emailTaken,
        );
      }
      return response;
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<void> sendPasswordResetEmail(String email, {String? redirectTo}) async {
    try {
      await _auth.resetPasswordForEmail(email.trim(), redirectTo: redirectTo);
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.updateUser(UserAttributes(password: newPassword));
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      await _auth.resend(type: OtpType.signup, email: email.trim());
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  // ---- MFA (admin) -------------------------------------------------------

  /// Lists enrolled factors. `.totp` holds only *verified* TOTP factors;
  /// `.all` also includes unverified (abandoned) enrolments.
  Future<AuthMFAListFactorsResponse> listFactors() async {
    try {
      return await _auth.mfa.listFactors();
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<AuthMFAEnrollResponse> enrollTotp({String? friendlyName}) async {
    try {
      return await _auth.mfa.enroll(
        factorType: FactorType.totp,
        friendlyName: friendlyName,
      );
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<void> challengeAndVerifyTotp({
    required String factorId,
    required String code,
  }) async {
    try {
      await _auth.mfa.challengeAndVerify(factorId: factorId, code: code.trim());
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  /// Removes an abandoned (never verified) factor so enrolment can restart.
  Future<void> unenrollFactor(String factorId) async {
    try {
      await _auth.mfa.unenroll(factorId);
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  /// Authenticator assurance level of the current session (`aal1`/`aal2`),
  /// or null when signed out.
  String? get currentAal => aalFromAccessToken(_auth.currentSession?.accessToken);

  /// Reads the `aal` claim from a JWT without verifying it (the server
  /// verifies every request; this is only used for client routing).
  static String? aalFromAccessToken(String? token) {
    if (token == null || token.isEmpty) return null;
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final json = jsonDecode(payload);
      if (json is Map<String, dynamic>) return json['aal'] as String?;
    } catch (_) {
      return null;
    }
    return null;
  }
}
