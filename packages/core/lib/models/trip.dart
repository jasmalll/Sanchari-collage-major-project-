import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip.freezed.dart';
part 'trip.g.dart';

@freezed
abstract class Trip with _$Trip {
  const factory Trip({
    required String id,
    required String organizerId,
    required String title,
    String? slug,
    String? description,
    required String destination,
    String? state,
    String? category,
    @Default(1) int durationDays,
    @Default(0) int durationNights,
    required double basePrice,
    @Default('INR') String currency,
    String? difficulty,
    @Default('draft') String status,
    String? coverImageUrl,
    @Default(<String>[]) List<String> highlights,
    @Default(<String>[]) List<String> inclusions,
    @Default(<String>[]) List<String> exclusions,
    @Default(0) double ratingAvg,
    @Default(0) int ratingCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Trip;

  factory Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);
}
