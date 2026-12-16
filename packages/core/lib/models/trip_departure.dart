import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_departure.freezed.dart';
part 'trip_departure.g.dart';

@freezed
abstract class TripDeparture with _$TripDeparture {
  const factory TripDeparture({
    required String id,
    required String tripId,
    required DateTime departureDate,
    DateTime? returnDate,
    required int totalSeats,
    required int availableSeats,
    double? priceOverride,
    @Default('open') String status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _TripDeparture;

  factory TripDeparture.fromJson(Map<String, dynamic> json) => _$TripDepartureFromJson(json);
}
