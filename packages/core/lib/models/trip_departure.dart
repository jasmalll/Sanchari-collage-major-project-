import 'package:flutter/foundation.dart';

@immutable
class TripDeparture {
  const TripDeparture({
    required this.id,
    required this.tripId,
    required this.departureDate,
    this.returnDate,
    required this.totalSeats,
    required this.availableSeats,
    this.priceOverride,
    this.status = 'open',
    this.createdAt,
    this.updatedAt,
  });

  factory TripDeparture.fromJson(Map<String, dynamic> json) {
    return TripDeparture(
      id: json['id'] as String,
      tripId: json['trip_id'] as String,
      departureDate: DateTime.parse(json['departure_date'] as String),
      returnDate: json['return_date'] == null ? null : DateTime.parse(json['return_date'] as String),
      totalSeats: (json['total_seats'] as num).toInt(),
      availableSeats: (json['available_seats'] as num).toInt(),
      priceOverride: json['price_override'] == null ? null : (json['price_override'] as num).toDouble(),
      status: json['status'] as String? ?? 'open',
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String tripId;
  final DateTime departureDate;
  final DateTime? returnDate;
  final int totalSeats;
  final int availableSeats;
  final double? priceOverride;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'trip_id': tripId,
      'departure_date': departureDate.toIso8601String(),
      'return_date': returnDate?.toIso8601String(),
      'total_seats': totalSeats,
      'available_seats': availableSeats,
      'price_override': priceOverride,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  TripDeparture copyWith({
    String? id,
    String? tripId,
    DateTime? departureDate,
    ValueGetter<DateTime?>? returnDate,
    int? totalSeats,
    int? availableSeats,
    ValueGetter<double?>? priceOverride,
    String? status,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return TripDeparture(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      departureDate: departureDate ?? this.departureDate,
      returnDate: returnDate != null ? returnDate() : this.returnDate,
      totalSeats: totalSeats ?? this.totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
      priceOverride: priceOverride != null ? priceOverride() : this.priceOverride,
      status: status ?? this.status,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TripDeparture &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.tripId == tripId &&
            other.departureDate == departureDate &&
            other.returnDate == returnDate &&
            other.totalSeats == totalSeats &&
            other.availableSeats == availableSeats &&
            other.priceOverride == priceOverride &&
            other.status == status &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        tripId,
        departureDate,
        returnDate,
        totalSeats,
        availableSeats,
        priceOverride,
        status,
        createdAt,
        updatedAt,
      ]);
}
