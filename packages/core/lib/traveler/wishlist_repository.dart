import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers.dart';
import '../services/supabase_service.dart';
import 'trip_repository.dart';

/// Assumes wishlists(user_id, trip_id) with a unique pair.
class WishlistRepository {
  WishlistRepository(this._client);
  final SupabaseClient _client;

  Future<Set<String>> fetchIds(String userId) async {
    final rows =
        await _client.from('wishlists').select('trip_id').eq('user_id', userId);
    return {for (final r in rows) r['trip_id'] as String};
  }

  Future<void> setWishlisted(String userId, String tripId, bool saved) async {
    if (saved) {
      await _client.from('wishlists').upsert(
          {'user_id': userId, 'trip_id': tripId},
          onConflict: 'user_id,trip_id');
    } else {
      await _client
          .from('wishlists')
          .delete()
          .eq('user_id', userId)
          .eq('trip_id', tripId);
    }
  }
}

final tripRepositoryProvider = Provider<TripRepository>(
    (ref) => TripRepository(ref.watch(supabaseClientProvider)));

final wishlistRepositoryProvider = Provider<WishlistRepository>(
    (ref) => WishlistRepository(ref.watch(supabaseClientProvider)));

class WishlistNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final user = ref.watch(currentAuthUserProvider);
    if (user == null) return <String>{};
    return ref.watch(wishlistRepositoryProvider).fetchIds(user.id);
  }

  /// Optimistic: updates at once, rolls back this trip if the write fails.
  Future<void> toggle(String tripId) async {
    final user = ref.read(currentAuthUserProvider);
    final ids = state.valueOrNull;
    if (user == null || ids == null) return;
    final saved = !ids.contains(tripId);
    _apply(tripId, saved);
    try {
      await ref
          .read(wishlistRepositoryProvider)
          .setWishlisted(user.id, tripId, saved);
    } catch (_) {
      _apply(tripId, !saved);
      rethrow;
    }
  }

  void _apply(String tripId, bool saved) {
    final next = {...?state.valueOrNull};
    saved ? next.add(tripId) : next.remove(tripId);
    state = AsyncData(next);
  }
}

final wishlistProvider =
    AsyncNotifierProvider<WishlistNotifier, Set<String>>(WishlistNotifier.new);
