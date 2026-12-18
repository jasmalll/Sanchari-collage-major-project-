import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';
import '../providers.dart';
import '../services/supabase_service.dart';
import 'booking_detail_bundle.dart';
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
    final imageUrl = _client.storage.from('trip-images').getPublicUrl;
    return rows
        .map((row) => BookingSummaryItem.fromJson(row, imageUrl: imageUrl))
        .toList();
  }

  Future<BookingDetailBundle> fetchBookingDetail(String bookingId) async {
    final row = await _client
        .from('bookings')
        .select('*, trips(title, destination, trip_images(*)), '
            'trip_departures(*), booking_travelers(*), '
            'booking_status_history(*), payments(*)')
        .eq('id', bookingId)
        .single();
    return BookingDetailBundle.fromJson(
      row,
      imageUrl: _client.storage.from('trip-images').getPublicUrl,
    );
  }

  /// The confirmed check here is for UX; RLS must enforce it.
  Future<void> submitReview({
    required String tripId,
    required String bookingId,
    required String userId,
    required int rating,
    String? comment,
  }) async {
    RangeError.checkValueInInterval(rating, 1, 5, 'rating');
    final booking = (await fetchBookingDetail(bookingId)).booking;
    if (booking.status != 'confirmed' ||
        booking.userId != userId ||
        booking.tripId != tripId) {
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

  Future<List<AppNotification>> fetchNotifications(String userId) async {
    final rows = await _client
      .from('notifications')
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false);
    return rows.map(AppNotification.fromJson).toList();
  }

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

final bookingDetailProvider = FutureProvider.autoDispose
    .family<BookingDetailBundle, String>((ref, bookingId) => ref
        .watch(travelerBookingRepositoryProvider)
        .fetchBookingDetail(bookingId));

final notificationRepositoryProvider = Provider<NotificationRepository>(
    (ref) => NotificationRepository(ref.watch(supabaseClientProvider)));

/// Invalidate after marking notifications as read.
final notificationsProvider =
    FutureProvider.autoDispose<List<AppNotification>>((ref) async {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) return const [];
  return ref.watch(notificationRepositoryProvider).fetchNotifications(user.id);
});

final unreadNotificationCountProvider = Provider.autoDispose<int>((ref) =>
    ref.watch(notificationsProvider).valueOrNull?.where((n) => !n.isRead).length ??
    0);

final myBookingsProvider =
    FutureProvider.autoDispose<List<BookingSummaryItem>>((ref) async {
  final user = ref.watch(currentAuthUserProvider);
  if (user == null) return const [];
  return ref.watch(travelerBookingRepositoryProvider).fetchMyBookings(user.id);
});
