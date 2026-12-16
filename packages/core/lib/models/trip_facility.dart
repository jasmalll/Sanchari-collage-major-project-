import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_facility.freezed.dart';
part 'trip_facility.g.dart';

@freezed
abstract class TripFacility with _$TripFacility {
  const factory TripFacility({
    required String id,
    required String tripId,
    required String name,
    String? icon,
    @Default(true) bool isIncluded,
  }) = _TripFacility;

  factory TripFacility.fromJson(Map<String, dynamic> json) => _$TripFacilityFromJson(json);
}
