import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers.dart';
import '../services/supabase_service.dart';
import 'booking_summary.dart';

typedef JsonMap = Map<String,dynamic>;

class TravelerBookingRepository {
  TravelerBookingRepository(this._client);
  final SupabaseClient _client;

  Future<List<BookingSummaryItem>> fetchMyBookings(String userId) async {
    final rows = await _client
        .from('bookings')
        .select('*, trips(title, destination, trip_images(*)), trip_departures(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map(BookingSummaryItem.fromJson).toList();
  }

  Future<JsonMap> fetchBookingDetail(String bookingId) => _client
      .from('bookings')
      .select('*, trips(title, destination), trip_departures(*), '
          'booking_travelers(*), booking_status_history(*), payments(*)')
      .eq('id', bookingId)
      .single();

  /// The confirmed check here is for UX; RLS must enforce it.
  Future<void> submitReview({
    required String tripId,
    required String bookingId,
    required String userId,
    required int rating,
    String? comment,
  }) async {
    final booking = await fetchBookingDetail(bookingId);
    if (booking['status'] != 'confirmed' ||
        booking['user_id'] != userId ||
        booking['trip_id'] != tripId) {
      throw StateError('Only confirmed bookings can be reviewed.');
    }
    await _client.from('reviews').insert({
      'trip_id': tripId,
      'booking_id': bookingId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
    });
  }

  Future<void> createComplaint({
    required String userId,
    String? bookingId,
    required String subject,
    required String description,
  }) =>
      _client.from('complaints').insert({
        'user_id': userId,
        'booking_id': bookingId,
        'subject': subject,
        'description': description,
      });
}

class NotificationRepository {
  NotificationRepository(this._client);
  final SupabaseClient _client;

  Future<List<JsonMap>> fetchNotifications(String userId) => _client
      .from('notifications')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false);

  Future<void> markAsRead(String id) =>
      _client.from('notifications').update({'is_read': true}).eq('id', id);

  Future<void> markAllAsRead(String userId) => _client
      .from('notifications')
      .update({'is_read': true})
      .eq('user_id', userId)
      .eq('is_read', false);
}

final travelerBookingRepositoryProvider = Provider<TravelerBookingRepository>(
    (ref) => TravelerBookingRepository(ref.watch(supabaseClientProvider)));

final notificationRepositoryProvider = Provider<NotificationRepository>(
    (ref) => NotificationRepository(ref.watch(supabaseClientProvider)));

/// Invalidate after marking notifications as read.
final unreadNotificationCountProvider =
    FutureProvider.autoDispose<int>((ref) async {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) return 0;
  final rows = await ref
      .watch(notificationRepositoryProvider)
      .fetchNotifications(user.id);
  return rows.where((n) => n['is_read'] != true).length;
});

final myBookingsProvider =
    FutureProvider.autoDispose<List<BookingSummaryItem>>((ref) async {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) return const [];
  return ref.watch(travelerBookingRepositoryProvider).fetchMyBookings(user.id);
});
