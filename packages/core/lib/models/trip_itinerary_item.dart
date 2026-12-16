import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_itinerary_item.freezed.dart';
part 'trip_itinerary_item.g.dart';

@freezed
abstract class TripItineraryItem with _$TripItineraryItem {
  const factory TripItineraryItem({
    required String id,
    required String tripId,
    required int dayNumber,
    required String title,
    String? description,
    String? location,
    @Default(0) int sortOrder,
  }) = _TripItineraryItem;

  factory TripItineraryItem.fromJson(Map<String, dynamic> json) => _$TripItineraryItemFromJson(json);
}
