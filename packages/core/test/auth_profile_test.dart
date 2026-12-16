import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String _jwt(Map<String, dynamic> claims) {
  String enc(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${enc({'alg': 'HS256'})}.${enc(claims)}.sig';
}

void main() {
  group('SanchariFailure.from', () {
    test('maps invalid credentials', () {
      final f = SanchariFailure.from(const AuthException('Invalid login credentials'));
      expect(f.kind, SanchariFailureKind.invalidCredentials);
      expect(f.message, 'Incorrect email or password.');
    });

    test('maps unverified email', () {
      final f = SanchariFailure.from(const AuthException('Email not confirmed'));
      expect(f.isEmailNotConfirmed, isTrue);
    });

    test('maps duplicate sign-up', () {
      final f = SanchariFailure.from(const AuthException('User already registered'));
      expect(f.kind, SanchariFailureKind.emailTaken);
    });

    test('maps rate limiting and invalid TOTP', () {
      expect(
        SanchariFailure.from(const AuthException('email rate limit exceeded')).kind,
        SanchariFailureKind.rateLimited,
      );
      expect(
        SanchariFailure.from(const AuthException('Invalid TOTP code entered')).kind,
        SanchariFailureKind.invalidMfaCode,
      );
    });

    test('maps RLS denial and generic Postgrest errors', () {
      final denied = SanchariFailure.from(
        const PostgrestException(message: 'new row violates row-level security', code: '42501'),
      );
      expect(denied.kind, SanchariFailureKind.permissionDenied);
    });

    test('maps network problems to offline', () {
      expect(SanchariFailure.from(TimeoutException('slow')).isOffline, isTrue);
      expect(
        SanchariFailure.from(Exception('SocketException: Failed host lookup')).isOffline,
        isTrue,
      );
    });

    test('unknown errors never leak internals', () {
      final f = SanchariFailure.from(StateError('secret stack detail'));
      expect(f.message, isNot(contains('secret')));
    });

    test('is idempotent for SanchariFailure', () {
      const original = SanchariFailure('x');
      expect(identical(SanchariFailure.from(original), original), isTrue);
    });
  });

  group('AuthRepository.aalFromAccessToken', () {
    test('reads aal claim', () {
      expect(AuthRepository.aalFromAccessToken(_jwt({'aal': 'aal2'})), 'aal2');
      expect(AuthRepository.aalFromAccessToken(_jwt({'aal': 'aal1'})), 'aal1');
    });

    test('returns null for missing/garbled tokens', () {
      expect(AuthRepository.aalFromAccessToken(null), isNull);
      expect(AuthRepository.aalFromAccessToken(''), isNull);
      expect(AuthRepository.aalFromAccessToken('not-a-jwt'), isNull);
      expect(AuthRepository.aalFromAccessToken('a.!!!.c'), isNull);
      expect(AuthRepository.aalFromAccessToken(_jwt({'sub': 'x'})), isNull);
    });
  });

  group('UserProfile role parsing', () {
    test('parses admin / suspended', () {
      final p = UserProfile.fromJson({'id': 'u1', 'role': 'admin', 'status': 'suspended'});
      expect(p.isAdmin, isTrue);
      expect(p.isSuspended, isTrue);
      expect(p.isActive, isFalse);
    });

    test('defaults to active traveler when columns are null', () {
      final p = UserProfile.fromJson({'id': 'u2', 'role': null, 'status': null});
      expect(p.isTraveler, isTrue);
      expect(p.isActive, isTrue);
      expect(p.isOrganizer, isFalse);
    });

    test('unknown role is not privileged', () {
      final p = UserProfile.fromJson({'id': 'u3', 'role': 'superuser'});
      expect(p.isAdmin, isFalse);
    });
  });

  group('OrganizerProfile parsing', () {
    test('reads KYC columns and remarks', () {
      final o = OrganizerProfile.fromJson({
        'id': 'o1',
        'user_id': 'u1',
        'business_name': 'Acme Tours',
        'support_email': 'help@acme.in',
        'support_phone': '9876543210',
        'verification_status': 'rejected',
        'verification_remarks': 'PAN unreadable',
      });
      expect(o.verificationStatus, 'rejected');
      expect(o.verificationRemarks, 'PAN unreadable');
      expect(o.supportEmail, 'help@acme.in');
    });
  });

  group('ProfileRepository helpers', () {
    test('builds userId/timestamp_filename path', () {
      final path = ProfileRepository.buildStoragePath(
        'user-1',
        'My PAN (1).pdf',
        now: DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
      expect(path, 'user-1/1700000000000_My_PAN__1_.pdf');
    });

    test('sanitises path traversal and empty names', () {
      expect(ProfileRepository.sanitizeFileName('../../etc/passwd'), 'passwd');
      expect(ProfileRepository.sanitizeFileName(''), 'document');
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('nope'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });
    test('password / confirm', () {
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('longenough'), isNull);
      expect(Validators.confirmPassword('x', 'y'), isNotNull);
      expect(Validators.confirmPassword('y', 'y'), isNull);
    });
    test('phone', () {
      expect(Validators.optionalPhone(''), isNull);
      expect(Validators.optionalPhone('9876543210'), isNull);
      expect(Validators.optionalPhone('+91 9876543210'), isNull);
      expect(Validators.optionalPhone('12345'), isNotNull);
    });
    test('GST and PAN', () {
      expect(Validators.gstNumber(''), isNull);
      expect(Validators.gstNumber('29ABCDE1234F1Z5'), isNull);
      expect(Validators.gstNumber('BAD'), isNotNull);
      expect(Validators.panNumber('ABCDE1234F'), isNull);
      expect(Validators.panNumber('abcde1234f'), isNull);
      expect(Validators.panNumber('1234'), isNotNull);
    });
    test('otp', () {
      expect(Validators.otp('123456'), isNull);
      expect(Validators.otp('12345'), isNotNull);
      expect(Validators.otp('12a456'), isNotNull);
    });
  });
}
