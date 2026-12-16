import 'package:flutter/foundation.dart';

@immutable
class Complaint {
  const Complaint({
    required this.id,
    this.bookingId,
    required this.userId,
    required this.subject,
    this.description,
    this.status = 'open',
    this.priority = 'normal',
    this.createdAt,
    this.updatedAt,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String?,
      userId: json['user_id'] as String,
      subject: json['subject'] as String,
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'open',
      priority: json['priority'] as String? ?? 'normal',
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String? bookingId;
  final String userId;
  final String subject;
  final String? description;
  final String status;
  final String priority;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_id': bookingId,
      'user_id': userId,
      'subject': subject,
      'description': description,
      'status': status,
      'priority': priority,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  Complaint copyWith({
    String? id,
    ValueGetter<String?>? bookingId,
    String? userId,
    String? subject,
    ValueGetter<String?>? description,
    String? status,
    String? priority,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return Complaint(
      id: id ?? this.id,
      bookingId: bookingId != null ? bookingId() : this.bookingId,
      userId: userId ?? this.userId,
      subject: subject ?? this.subject,
      description: description != null ? description() : this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Complaint &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.bookingId == bookingId &&
            other.userId == userId &&
            other.subject == subject &&
            other.description == description &&
            other.status == status &&
            other.priority == priority &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        bookingId,
        userId,
        subject,
        description,
        status,
        priority,
        createdAt,
        updatedAt,
      ]);
}
