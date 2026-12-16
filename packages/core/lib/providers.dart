import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_repository.dart';
import 'models/organizer_document.dart';
import 'models/organizer_profile.dart';
import 'models/user_profile.dart';
import 'profile/profile_repository.dart';
import 'services/supabase_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider).auth);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(supabaseClientProvider));
});

/// The signed-in auth user (null when signed out). Rebuilds on every auth
/// event. Tests override this instead of initialising Supabase.
final currentAuthUserProvider = Provider<User?>((ref) {
  ref.watch(authStateChangesProvider);
  return ref.watch(supabaseClientProvider).auth.currentUser;
});

/// Authenticator assurance level of the session: `aal1`, `aal2` or null.
final currentAalProvider = Provider<String?>((ref) {
  ref.watch(authStateChangesProvider);
  return ref.watch(authRepositoryProvider).currentAal;
});

/// Live `public.profiles` row of the signed-in user (null if none yet).
final currentUserProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) return Stream<UserProfile?>.value(null);
  return ref.watch(profileRepositoryProvider).watchProfile(user.id);
});

/// Live organizer application / profile of the signed-in user.
final currentOrganizerProfileProvider = StreamProvider<OrganizerProfile?>((ref) {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) return Stream<OrganizerProfile?>.value(null);
  return ref.watch(profileRepositoryProvider).watchOrganizerProfile(user.id);
});

final organizerDocumentsProvider = FutureProvider.autoDispose
    .family<List<OrganizerDocument>, String>((ref, organizerId) {
  return ref.watch(profileRepositoryProvider).fetchOrganizerDocuments(organizerId);
});
