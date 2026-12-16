import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    this.fullName,
    this.email,
    this.phone,
    this.avatarUrl,
    this.role = 'traveler',
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: json['role'] as String? ?? 'traveler',
      status: json['status'] as String? ?? 'active',
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String? fullName;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String role;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isAdmin => role == 'admin';
  bool get isOrganizer => role == 'organizer';
  bool get isTraveler => role == 'traveler';
  bool get isSuspended => status == 'suspended';
  bool get isActive => status == 'active';

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'role': role,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  UserProfile copyWith({
    String? id,
    ValueGetter<String?>? fullName,
    ValueGetter<String?>? email,
    ValueGetter<String?>? phone,
    ValueGetter<String?>? avatarUrl,
    String? role,
    String? status,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName != null ? fullName() : this.fullName,
      email: email != null ? email() : this.email,
      phone: phone != null ? phone() : this.phone,
      avatarUrl: avatarUrl != null ? avatarUrl() : this.avatarUrl,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserProfile &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.fullName == fullName &&
            other.email == email &&
            other.phone == phone &&
            other.avatarUrl == avatarUrl &&
            other.role == role &&
            other.status == status &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        fullName,
        email,
        phone,
        avatarUrl,
        role,
        status,
        createdAt,
        updatedAt,
      ]);
}
