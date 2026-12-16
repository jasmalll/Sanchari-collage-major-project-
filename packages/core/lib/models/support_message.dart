import 'package:flutter/foundation.dart';

@immutable
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.complaintId,
    required this.senderId,
    required this.message,
    this.createdAt,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      id: json['id'] as String,
      complaintId: json['complaint_id'] as String,
      senderId: json['sender_id'] as String,
      message: json['message'] as String,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String complaintId;
  final String senderId;
  final String message;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'complaint_id': complaintId,
      'sender_id': senderId,
      'message': message,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  SupportMessage copyWith({
    String? id,
    String? complaintId,
    String? senderId,
    String? message,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return SupportMessage(
      id: id ?? this.id,
      complaintId: complaintId ?? this.complaintId,
      senderId: senderId ?? this.senderId,
      message: message ?? this.message,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SupportMessage &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.complaintId == complaintId &&
            other.senderId == senderId &&
            other.message == message &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        complaintId,
        senderId,
        message,
        createdAt,
      ]);
}
