import 'package:flutter/foundation.dart';

@immutable
class OrganizerProfile {
  const OrganizerProfile({
    required this.id,
    required this.userId,
    required this.businessName,
    this.description,
    this.contactEmail,
    this.contactPhone,
    this.gstNumber,
    this.panNumber,
    this.city,
    this.state,
    this.verificationStatus = 'pending',
    this.rejectionReason,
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
      contactEmail: json['contact_email'] as String?,
      contactPhone: json['contact_phone'] as String?,
      gstNumber: json['gst_number'] as String?,
      panNumber: json['pan_number'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      rejectionReason: json['rejection_reason'] as String?,
      commissionRate: json['commission_rate'] == null ? 0.0 : (json['commission_rate'] as num).toDouble(),
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String userId;
  final String businessName;
  final String? description;
  final String? contactEmail;
  final String? contactPhone;
  final String? gstNumber;
  final String? panNumber;
  final String? city;
  final String? state;
  final String verificationStatus;
  final String? rejectionReason;
  final double commissionRate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'business_name': businessName,
      'description': description,
      'contact_email': contactEmail,
      'contact_phone': contactPhone,
      'gst_number': gstNumber,
      'pan_number': panNumber,
      'city': city,
      'state': state,
      'verification_status': verificationStatus,
      'rejection_reason': rejectionReason,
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
    ValueGetter<String?>? contactEmail,
    ValueGetter<String?>? contactPhone,
    ValueGetter<String?>? gstNumber,
    ValueGetter<String?>? panNumber,
    ValueGetter<String?>? city,
    ValueGetter<String?>? state,
    String? verificationStatus,
    ValueGetter<String?>? rejectionReason,
    double? commissionRate,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return OrganizerProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      description: description != null ? description() : this.description,
      contactEmail: contactEmail != null ? contactEmail() : this.contactEmail,
      contactPhone: contactPhone != null ? contactPhone() : this.contactPhone,
      gstNumber: gstNumber != null ? gstNumber() : this.gstNumber,
      panNumber: panNumber != null ? panNumber() : this.panNumber,
      city: city != null ? city() : this.city,
      state: state != null ? state() : this.state,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      rejectionReason: rejectionReason != null ? rejectionReason() : this.rejectionReason,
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
            other.contactEmail == contactEmail &&
            other.contactPhone == contactPhone &&
            other.gstNumber == gstNumber &&
            other.panNumber == panNumber &&
            other.city == city &&
            other.state == state &&
            other.verificationStatus == verificationStatus &&
            other.rejectionReason == rejectionReason &&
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
        contactEmail,
        contactPhone,
        gstNumber,
        panNumber,
        city,
        state,
        verificationStatus,
        rejectionReason,
        commissionRate,
        createdAt,
        updatedAt,
      ]);
}
