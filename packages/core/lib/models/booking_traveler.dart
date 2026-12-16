import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking_traveler.freezed.dart';
part 'booking_traveler.g.dart';

@freezed
abstract class BookingTraveler with _$BookingTraveler {
  const factory BookingTraveler({
    required String id,
    required String bookingId,
    required String fullName,
    int? age,
    String? gender,
    String? idProofType,
    String? idProofPath,
    @Default(false) bool isPrimary,
  }) = _BookingTraveler;

  factory BookingTraveler.fromJson(Map<String, dynamic> json) => _$BookingTravelerFromJson(json);
}
