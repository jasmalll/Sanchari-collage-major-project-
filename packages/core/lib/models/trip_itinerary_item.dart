import 'package:flutter/foundation.dart';

@immutable
class TripItineraryItem {
  const TripItineraryItem({
    required this.id,
    required this.tripId,
    required this.dayNumber,
    required this.title,
    this.description,
    this.location,
    this.sortOrder = 0,
  });

  factory TripItineraryItem.fromJson(Map<String, dynamic> json) {
    return TripItineraryItem(
      id: json['id'] as String,
      tripId: json['trip_id'] as String,
      dayNumber: (json['day_number'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String?,
      location: json['location'] as String?,
      sortOrder: json['sort_order'] == null ? 0 : (json['sort_order'] as num).toInt(),
    );
  }

  final String id;
  final String tripId;
  final int dayNumber;
  final String title;
  final String? description;
  final String? location;
  final int sortOrder;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'trip_id': tripId,
      'day_number': dayNumber,
      'title': title,
      'description': description,
      'location': location,
      'sort_order': sortOrder,
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  TripItineraryItem copyWith({
    String? id,
    String? tripId,
    int? dayNumber,
    String? title,
    ValueGetter<String?>? description,
    ValueGetter<String?>? location,
    int? sortOrder,
  }) {
    return TripItineraryItem(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      dayNumber: dayNumber ?? this.dayNumber,
      title: title ?? this.title,
      description: description != null ? description() : this.description,
      location: location != null ? location() : this.location,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TripItineraryItem &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.tripId == tripId &&
            other.dayNumber == dayNumber &&
            other.title == title &&
            other.description == description &&
            other.location == location &&
            other.sortOrder == sortOrder;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        tripId,
        dayNumber,
        title,
        description,
        location,
        sortOrder,
      ]);
}
