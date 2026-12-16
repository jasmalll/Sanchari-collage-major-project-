import 'package:flutter/foundation.dart';

@immutable
class BookingStatusHistory {
  const BookingStatusHistory({
    required this.id,
    required this.bookingId,
    this.fromStatus,
    required this.toStatus,
    this.changedBy,
    this.note,
    this.createdAt,
  });

  factory BookingStatusHistory.fromJson(Map<String, dynamic> json) {
    return BookingStatusHistory(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      fromStatus: json['from_status'] as String?,
      toStatus: json['to_status'] as String,
      changedBy: json['changed_by'] as String?,
      note: json['note'] as String?,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String bookingId;
  final String? fromStatus;
  final String toStatus;
  final String? changedBy;
  final String? note;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_id': bookingId,
      'from_status': fromStatus,
      'to_status': toStatus,
      'changed_by': changedBy,
      'note': note,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  BookingStatusHistory copyWith({
    String? id,
    String? bookingId,
    ValueGetter<String?>? fromStatus,
    String? toStatus,
    ValueGetter<String?>? changedBy,
    ValueGetter<String?>? note,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return BookingStatusHistory(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      fromStatus: fromStatus != null ? fromStatus() : this.fromStatus,
      toStatus: toStatus ?? this.toStatus,
      changedBy: changedBy != null ? changedBy() : this.changedBy,
      note: note != null ? note() : this.note,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BookingStatusHistory &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.bookingId == bookingId &&
            other.fromStatus == fromStatus &&
            other.toStatus == toStatus &&
            other.changedBy == changedBy &&
            other.note == note &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        bookingId,
        fromStatus,
        toStatus,
        changedBy,
        note,
        createdAt,
      ]);
}
