import 'package:flutter/foundation.dart';

@immutable
class TripFacility {
  const TripFacility({
    required this.id,
    required this.tripId,
    required this.name,
    this.icon,
    this.isIncluded = true,
  });

  factory TripFacility.fromJson(Map<String, dynamic> json) {
    return TripFacility(
      id: json['id'] as String,
      tripId: json['trip_id'] as String,
      name: json['label'] as String,
      icon: json['icon'] as String?,
      isIncluded: json['is_included'] as bool? ?? true,
    );
  }

  final String id;
  final String tripId;
  final String name;
  final String? icon;
  final bool isIncluded;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'trip_id': tripId,
      'label': name,
      'icon': icon,
      'is_included': isIncluded,
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  TripFacility copyWith({
    String? id,
    String? tripId,
    String? name,
    ValueGetter<String?>? icon,
    bool? isIncluded,
  }) {
    return TripFacility(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      icon: icon != null ? icon() : this.icon,
      isIncluded: isIncluded ?? this.isIncluded,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TripFacility &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.tripId == tripId &&
            other.name == name &&
            other.icon == icon &&
            other.isIncluded == isIncluded;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        tripId,
        name,
        icon,
        isIncluded,
      ]);
}
