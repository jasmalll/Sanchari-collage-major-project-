import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanchari_core/sanchari_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeWishlist implements WishlistRepository {
  @override
  Future<Set<String>> fetchIds(String userId) async => {'t'};

  @override
  Future<void> setWishlisted(String userId, String tripId, bool saved) async {}
}

User fakeUser({bool verified = true}) => User(
      id: 'user-1',
      appMetadata: const <String, dynamic>{},
      userMetadata: const <String, dynamic>{},
      aud: 'authenticated',
      createdAt: '2026-01-01T00:00:00Z',
      email: 'asha@example.com',
      emailConfirmedAt: verified ? '2026-01-01T00:00:00Z' : null,
    );

/// Overrides that keep every provider away from `Supabase.instance`.
List<Override> signedOut() => <Override>[
      authStateChangesProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentAuthUserProvider.overrideWithValue(null),
      currentUserProfileProvider.overrideWith((ref) => Stream<UserProfile?>.value(null)),
      currentOrganizerProfileProvider.overrideWith((ref) => Stream<OrganizerProfile?>.value(null)),
    ];

List<Override> signedIn({
  String role = 'traveler',
  String status = 'active',
  bool verified = true,
  OrganizerProfile? organizer,
}) =>
    <Override>[
      authStateChangesProvider.overrideWith((ref) => const Stream<AuthState>.empty()),
      currentAuthUserProvider.overrideWithValue(fakeUser(verified: verified)),
      currentUserProfileProvider.overrideWith(
        (ref) => Stream<UserProfile?>.value(
          UserProfile(id: 'user-1', fullName: 'Asha Rao', email: 'asha@example.com', role: role, status: status),
        ),
      ),
      currentOrganizerProfileProvider.overrideWith((ref) => Stream<OrganizerProfile?>.value(organizer)),
      featuredTripsProvider.overrideWith((ref) async => <Trip>[]),
      notificationsProvider.overrideWith((ref) async => <AppNotification>[]),
      wishlistRepositoryProvider.overrideWithValue(FakeWishlist()),
    ];
