import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    this.body,
    this.type,
    this.data = const <String, dynamic>{},
    this.isRead = false,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      body: json['body'] as String?,
      type: json['type'] as String?,
      data: json['data'] == null ? const <String, dynamic>{} : Map<String, dynamic>.unmodifiable(json['data'] as Map),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String userId;
  final String title;
  final String? body;
  final String? type;
  final Map<String, dynamic> data;
  final bool isRead;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type,
      'data': data,
      'is_read': isRead,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    ValueGetter<String?>? body,
    ValueGetter<String?>? type,
    Map<String, dynamic>? data,
    bool? isRead,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body != null ? body() : this.body,
      type: type != null ? type() : this.type,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppNotification &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.userId == userId &&
            other.title == title &&
            other.body == body &&
            other.type == type &&
            const DeepCollectionEquality().equals(other.data, data) &&
            other.isRead == isRead &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        userId,
        title,
        body,
        type,
        const DeepCollectionEquality().hash(data),
        isRead,
        createdAt,
      ]);
}
