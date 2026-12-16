import 'package:flutter/foundation.dart';

@immutable
class OrganizerProfile {
  const OrganizerProfile({
    required this.id,
    required this.userId,
    required this.businessName,
    this.description,
    this.supportEmail,
    this.supportPhone,
    this.gstNumber,
    this.panNumber,
    this.city,
    this.state,
    this.verificationStatus = 'pending',
    this.verificationRemarks,
    this.commissionRate = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory OrganizerProfile.fromJson(Map<String, dynamic> json) {
    return OrganizerProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      businessName: json['business_name'] as String,
      description: json['description'] as String?,
      supportEmail: json['support_email'] as String?,
      supportPhone: json['support_phone'] as String?,
      gstNumber: json['gst_number'] as String?,
      panNumber: json['pan_number'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      verificationRemarks: json['verification_remarks'] as String?,
      commissionRate: json['commission_rate'] == null ? 0.0 : (json['commission_rate'] as num).toDouble(),
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String userId;
  final String businessName;
  final String? description;
  final String? supportEmail;
  final String? supportPhone;
  final String? gstNumber;
  final String? panNumber;
  final String? city;
  final String? state;
  final String verificationStatus;
  final String? verificationRemarks;
  final double commissionRate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'business_name': businessName,
      'description': description,
      'support_email': supportEmail,
      'support_phone': supportPhone,
      'gst_number': gstNumber,
      'pan_number': panNumber,
      'city': city,
      'state': state,
      'verification_status': verificationStatus,
      'verification_remarks': verificationRemarks,
      'commission_rate': commissionRate,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  OrganizerProfile copyWith({
    String? id,
    String? userId,
    String? businessName,
    ValueGetter<String?>? description,
    ValueGetter<String?>? supportEmail,
    ValueGetter<String?>? supportPhone,
    ValueGetter<String?>? gstNumber,
    ValueGetter<String?>? panNumber,
    ValueGetter<String?>? city,
    ValueGetter<String?>? state,
    String? verificationStatus,
    ValueGetter<String?>? verificationRemarks,
    double? commissionRate,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return OrganizerProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      description: description != null ? description() : this.description,
      supportEmail: supportEmail != null ? supportEmail() : this.supportEmail,
      supportPhone: supportPhone != null ? supportPhone() : this.supportPhone,
      gstNumber: gstNumber != null ? gstNumber() : this.gstNumber,
      panNumber: panNumber != null ? panNumber() : this.panNumber,
      city: city != null ? city() : this.city,
      state: state != null ? state() : this.state,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationRemarks: verificationRemarks != null ? verificationRemarks() : this.verificationRemarks,
      commissionRate: commissionRate ?? this.commissionRate,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OrganizerProfile &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.userId == userId &&
            other.businessName == businessName &&
            other.description == description &&
            other.supportEmail == supportEmail &&
            other.supportPhone == supportPhone &&
            other.gstNumber == gstNumber &&
            other.panNumber == panNumber &&
            other.city == city &&
            other.state == state &&
            other.verificationStatus == verificationStatus &&
            other.verificationRemarks == verificationRemarks &&
            other.commissionRate == commissionRate &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        userId,
        businessName,
        description,
        supportEmail,
        supportPhone,
        gstNumber,
        panNumber,
        city,
        state,
        verificationStatus,
        verificationRemarks,
        commissionRate,
        createdAt,
        updatedAt,
      ]);
}
