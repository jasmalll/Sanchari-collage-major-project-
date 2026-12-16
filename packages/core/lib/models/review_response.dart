import 'package:flutter/foundation.dart';

@immutable
class ReviewResponse {
  const ReviewResponse({
    required this.id,
    required this.reviewId,
    required this.organizerId,
    required this.response,
    this.createdAt,
  });

  factory ReviewResponse.fromJson(Map<String, dynamic> json) {
    return ReviewResponse(
      id: json['id'] as String,
      reviewId: json['review_id'] as String,
      organizerId: json['organizer_id'] as String,
      response: json['response_text'] as String,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String reviewId;
  final String organizerId;
  final String response;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'review_id': reviewId,
      'organizer_id': organizerId,
      'response_text': response,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  ReviewResponse copyWith({
    String? id,
    String? reviewId,
    String? organizerId,
    String? response,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return ReviewResponse(
      id: id ?? this.id,
      reviewId: reviewId ?? this.reviewId,
      organizerId: organizerId ?? this.organizerId,
      response: response ?? this.response,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ReviewResponse &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.reviewId == reviewId &&
            other.organizerId == organizerId &&
            other.response == response &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        reviewId,
        organizerId,
        response,
        createdAt,
      ]);
}
