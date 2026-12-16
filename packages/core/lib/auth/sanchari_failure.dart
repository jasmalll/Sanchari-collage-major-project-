import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// A user-presentable failure raised by the auth/profile repositories.
///
/// Repositories never leak raw Supabase / network exceptions to the UI; they
/// convert them with [SanchariFailure.from] so screens can show [message].
class SanchariFailure implements Exception {
  const SanchariFailure(
    this.message, {
    this.kind = SanchariFailureKind.unknown,
  });

  factory SanchariFailure.from(Object error) {
    if (error is SanchariFailure) return error;

    if (error is AuthException) {
      final raw = error.message;
      final text = raw.toLowerCase();
      if (text.contains('invalid login credentials')) {
        return const SanchariFailure(
          'Incorrect email or password.',
          kind: SanchariFailureKind.invalidCredentials,
        );
      }
      if (text.contains('email not confirmed')) {
        return const SanchariFailure(
          'Please verify your email address before signing in.',
          kind: SanchariFailureKind.emailNotConfirmed,
        );
      }
      if (text.contains('already registered') ||
          text.contains('already been registered')) {
        return const SanchariFailure(
          'An account with this email already exists.',
          kind: SanchariFailureKind.emailTaken,
        );
      }
      if (text.contains('password should be') ||
          text.contains('weak password') ||
          error is AuthWeakPasswordException) {
        return SanchariFailure(
          raw.isEmpty ? 'Please choose a stronger password.' : raw,
          kind: SanchariFailureKind.weakPassword,
        );
      }
      if (text.contains('rate limit') || text.contains('too many')) {
        return const SanchariFailure(
          'Too many attempts. Please wait a moment and try again.',
          kind: SanchariFailureKind.rateLimited,
        );
      }
      if (text.contains('invalid totp') ||
          text.contains('invalid mfa') ||
          text.contains('code is invalid')) {
        return const SanchariFailure(
          'That code is not valid. Check your authenticator app and retry.',
          kind: SanchariFailureKind.invalidMfaCode,
        );
      }
      if (_looksOffline(raw)) return _offline;
      return SanchariFailure(raw.isEmpty ? 'Authentication failed.' : raw);
    }

    if (error is PostgrestException) {
      return SanchariFailure(
        error.message.isEmpty ? 'The request could not be completed.' : error.message,
        kind: error.code == '42501'
            ? SanchariFailureKind.permissionDenied
            : SanchariFailureKind.unknown,
      );
    }

    if (error is StorageException) {
      return SanchariFailure(
        error.message.isEmpty ? 'File upload failed.' : error.message,
      );
    }

    if (error is TimeoutException) return _offline;
    if (_looksOffline(error.toString())) return _offline;

    return const SanchariFailure('Something went wrong. Please try again.');
  }

  static const SanchariFailure _offline = SanchariFailure(
    'You appear to be offline. Check your connection and try again.',
    kind: SanchariFailureKind.offline,
  );

  static bool _looksOffline(String text) {
    final t = text.toLowerCase();
    return t.contains('socketexception') ||
        t.contains('clientexception') ||
        t.contains('failed host lookup') ||
        t.contains('xmlhttprequest') ||
        t.contains('network is unreachable') ||
        t.contains('connection refused');
  }

  final String message;
  final SanchariFailureKind kind;

  bool get isOffline => kind == SanchariFailureKind.offline;
  bool get isEmailNotConfirmed => kind == SanchariFailureKind.emailNotConfirmed;

  @override
  String toString() => message;
}

enum SanchariFailureKind {
  unknown,
  offline,
  invalidCredentials,
  emailNotConfirmed,
  emailTaken,
  weakPassword,
  rateLimited,
  invalidMfaCode,
  permissionDenied,
}
