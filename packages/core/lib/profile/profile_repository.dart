import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/sanchari_failure.dart';
import '../models/organizer_document.dart';
import '../models/organizer_profile.dart';
import '../models/user_profile.dart';

/// Reads/writes `public.profiles`, `public.organizer_profiles`,
/// `public.organizer_documents` and the private `organizer-documents` bucket.
///
/// Authorisation is enforced by RLS / storage policies (see
/// `supabase/migrations/`); this class only shapes requests.
class ProfileRepository {
  const ProfileRepository(this._client);

  final SupabaseClient _client;

  static const String profilesTable = 'profiles';
  static const String organizerProfilesTable = 'organizer_profiles';
  static const String organizerDocumentsTable = 'organizer_documents';
  static const String organizerBucket = 'organizer-documents';

  static const List<String> kycDocTypes = ['id_proof', 'business_registration'];

  // ---- Traveler profile --------------------------------------------------

  /// Fetches the profile row. The `on_auth_user_created` trigger inserts it
  /// moments after sign-up, so a missing row is retried briefly before
  /// returning null.
  Future<UserProfile?> fetchProfile(
    String userId, {
    int attempts = 4,
    Duration retryDelay = const Duration(milliseconds: 500),
  }) async {
    try {
      for (var i = 0; i < attempts; i++) {
        final row = await _client
            .from(profilesTable)
            .select()
            .eq('id', userId)
            .maybeSingle();
        if (row != null) return UserProfile.fromJson(row);
        if (i < attempts - 1) await Future<void>.delayed(retryDelay);
      }
      return null;
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  /// Emits the current profile, then live updates (e.g. an admin suspending
  /// the account). If realtime is unavailable the stream simply completes
  /// after the initial value.
  Stream<UserProfile?> watchProfile(String userId) async* {
    yield await fetchProfile(userId);
    try {
      yield* _client
          .from(profilesTable)
          .stream(primaryKey: ['id'])
          .eq('id', userId)
          .map((rows) => rows.isEmpty ? null : UserProfile.fromJson(rows.first));
    } catch (_) {
      // Realtime unavailable: keep the last fetched value.
    }
  }

  Future<UserProfile> updateProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    final changes = <String, dynamic>{
      if (fullName != null) 'full_name': fullName.trim(),
      if (phone != null) 'phone': phone.trim().isEmpty ? null : phone.trim(),
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
    if (changes.isEmpty) {
      final current = await fetchProfile(userId, attempts: 1);
      if (current == null) {
        throw const SanchariFailure('Profile not found.');
      }
      return current;
    }
    try {
      final row = await _client
          .from(profilesTable)
          .update(changes)
          .eq('id', userId)
          .select()
          .single();
      return UserProfile.fromJson(row);
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  // ---- Organizer profile & KYC -------------------------------------------

  Future<OrganizerProfile?> fetchOrganizerProfile(String userId) async {
    try {
      final row = await _client
          .from(organizerProfilesTable)
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      return row == null ? null : OrganizerProfile.fromJson(row);
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Stream<OrganizerProfile?> watchOrganizerProfile(String userId) async* {
    yield await fetchOrganizerProfile(userId);
    try {
      yield* _client
          .from(organizerProfilesTable)
          .stream(primaryKey: ['id'])
          .eq('user_id', userId)
          .map((rows) =>
              rows.isEmpty ? null : OrganizerProfile.fromJson(rows.first));
    } catch (_) {
      // Realtime unavailable: keep the last fetched value.
    }
  }

  /// Creates the organizer profile, or updates it (a rejected application is
  /// moved back to `pending` on resubmission). Approval can only be granted
  /// by an admin; RLS/trigger enforce that server-side.
  Future<OrganizerProfile> saveOrganizerProfile({
    required String userId,
    required String businessName,
    String? description,
    String? gstNumber,
    required String panNumber,
    required String supportEmail,
    required String supportPhone,
  }) async {
    String? blankToNull(String? v) =>
        (v == null || v.trim().isEmpty) ? null : v.trim();
    final fields = <String, dynamic>{
      'business_name': businessName.trim(),
      'description': blankToNull(description),
      'gst_number': blankToNull(gstNumber)?.toUpperCase(),
      'pan_number': panNumber.trim().toUpperCase(),
      'support_email': supportEmail.trim(),
      'support_phone': supportPhone.trim(),
    };
    try {
      final existing = await fetchOrganizerProfile(userId);
      final Map<String, dynamic> row;
      if (existing == null) {
        row = await _client
            .from(organizerProfilesTable)
            .insert(<String, dynamic>{'user_id': userId, ...fields})
            .select()
            .single();
      } else {
        row = await _client
            .from(organizerProfilesTable)
            .update(<String, dynamic>{
              ...fields,
              if (existing.verificationStatus == 'rejected')
                'verification_status': 'pending',
            })
            .eq('id', existing.id)
            .select()
            .single();
      }
      return OrganizerProfile.fromJson(row);
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  Future<List<OrganizerDocument>> fetchOrganizerDocuments(
    String organizerId,
  ) async {
    try {
      final rows = await _client
          .from(organizerDocumentsTable)
          .select()
          .eq('organizer_id', organizerId)
          .order('created_at', ascending: false);
      return rows.map(OrganizerDocument.fromJson).toList();
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  /// Uploads [bytes] to the private bucket under
  /// `${userId}/${timestamp}_${filename}` and records the metadata row.
  Future<OrganizerDocument> uploadKycDocument({
    required String userId,
    required String organizerId,
    required String docType,
    required String fileName,
    required Uint8List bytes,
    String? contentType,
  }) async {
    if (!kycDocTypes.contains(docType)) {
      throw SanchariFailure('Unsupported document type: $docType');
    }
    final path = buildStoragePath(userId, fileName);
    try {
      await _client.storage.from(organizerBucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );
    } catch (e) {
      throw SanchariFailure.from(e);
    }
    try {
      final row = await _client
          .from(organizerDocumentsTable)
          .insert(<String, dynamic>{
            'organizer_id': organizerId,
            'doc_type': docType,
            'storage_path': path,
            'status': 'pending',
          })
          .select()
          .single();
      return OrganizerDocument.fromJson(row);
    } catch (e) {
      // Don't leave an orphaned file behind if the metadata insert failed.
      try {
        await _client.storage.from(organizerBucket).remove([path]);
      } catch (_) {}
      throw SanchariFailure.from(e);
    }
  }

  // ---- Pure helpers (unit-tested) ----------------------------------------

  static String sanitizeFileName(String name) {
    final base = name.split(RegExp(r'[\\/]')).last;
    final cleaned = base.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return cleaned.isEmpty ? 'document' : cleaned;
  }

  static String buildStoragePath(
    String userId,
    String fileName, {
    DateTime? now,
  }) {
    final ts = (now ?? DateTime.now()).millisecondsSinceEpoch;
    return '$userId/${ts}_${sanitizeFileName(fileName)}';
  }
}
