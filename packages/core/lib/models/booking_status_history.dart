import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking_status_history.freezed.dart';
part 'booking_status_history.g.dart';

@freezed
abstract class BookingStatusHistory with _$BookingStatusHistory {
  const factory BookingStatusHistory({
    required String id,
    required String bookingId,
    String? fromStatus,
    required String toStatus,
    String? changedBy,
    String? note,
    DateTime? createdAt,
  }) = _BookingStatusHistory;

  factory BookingStatusHistory.fromJson(Map<String, dynamic> json) => _$BookingStatusHistoryFromJson(json);
}
