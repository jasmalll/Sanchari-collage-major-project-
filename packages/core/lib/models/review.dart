import 'package:flutter/foundation.dart';

@immutable
class Review {
  const Review({
    required this.id,
    this.bookingId,
    required this.tripId,
    required this.travelerId,
    required this.rating,
    this.title,
    this.comment,
    this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String?,
      tripId: json['trip_id'] as String,
      travelerId: json['traveler_id'] as String,
      rating: (json['rating'] as num).toInt(),
      title: json['title'] as String?,
      comment: json['comment'] as String?,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String? bookingId;
  final String tripId;
  final String travelerId;
  final int rating;
  final String? title;
  final String? comment;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_id': bookingId,
      'trip_id': tripId,
      'traveler_id': travelerId,
      'rating': rating,
      'title': title,
      'comment': comment,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  Review copyWith({
    String? id,
    ValueGetter<String?>? bookingId,
    String? tripId,
    String? travelerId,
    int? rating,
    ValueGetter<String?>? title,
    ValueGetter<String?>? comment,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return Review(
      id: id ?? this.id,
      bookingId: bookingId != null ? bookingId() : this.bookingId,
      tripId: tripId ?? this.tripId,
      travelerId: travelerId ?? this.travelerId,
      rating: rating ?? this.rating,
      title: title != null ? title() : this.title,
      comment: comment != null ? comment() : this.comment,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Review &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.bookingId == bookingId &&
            other.tripId == tripId &&
            other.travelerId == travelerId &&
            other.rating == rating &&
            other.title == title &&
            other.comment == comment &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        bookingId,
        tripId,
        travelerId,
        rating,
        title,
        comment,
        createdAt,
      ]);
}
