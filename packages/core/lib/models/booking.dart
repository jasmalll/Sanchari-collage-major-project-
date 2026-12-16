import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

@freezed
abstract class Booking with _$Booking {
  const factory Booking({
    required String id,
    String? bookingRef,
    required String travelerId,
    required String tripId,
    required String departureId,
    @Default('pending') String status,
    required int seats,
    @Default(0) double subtotal,
    @Default(0) double discountAmount,
    @Default(0) double taxAmount,
    @Default(0) double totalAmount,
    @Default('INR') String currency,
    String? couponId,
    DateTime? expiresAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);
}
