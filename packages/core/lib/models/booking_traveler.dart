import 'package:flutter/foundation.dart';

@immutable
class BookingTraveler {
  const BookingTraveler({
    required this.id,
    required this.bookingId,
    required this.fullName,
    this.age,
    this.gender,
    this.idProofType,
    this.idProofPath,
    this.isPrimary = false,
  });

  factory BookingTraveler.fromJson(Map<String, dynamic> json) {
    return BookingTraveler(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      fullName: json['full_name'] as String,
      age: json['age'] == null ? null : (json['age'] as num).toInt(),
      gender: json['gender'] as String?,
      idProofType: json['id_proof_type'] as String?,
      idProofPath: json['id_proof_path'] as String?,
      isPrimary: json['is_primary'] as bool? ?? false,
    );
  }

  final String id;
  final String bookingId;
  final String fullName;
  final int? age;
  final String? gender;
  final String? idProofType;
  final String? idProofPath;
  final bool isPrimary;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_id': bookingId,
      'full_name': fullName,
      'age': age,
      'gender': gender,
      'id_proof_type': idProofType,
      'id_proof_path': idProofPath,
      'is_primary': isPrimary,
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  BookingTraveler copyWith({
    String? id,
    String? bookingId,
    String? fullName,
    ValueGetter<int?>? age,
    ValueGetter<String?>? gender,
    ValueGetter<String?>? idProofType,
    ValueGetter<String?>? idProofPath,
    bool? isPrimary,
  }) {
    return BookingTraveler(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      fullName: fullName ?? this.fullName,
      age: age != null ? age() : this.age,
      gender: gender != null ? gender() : this.gender,
      idProofType: idProofType != null ? idProofType() : this.idProofType,
      idProofPath: idProofPath != null ? idProofPath() : this.idProofPath,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BookingTraveler &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.bookingId == bookingId &&
            other.fullName == fullName &&
            other.age == age &&
            other.gender == gender &&
            other.idProofType == idProofType &&
            other.idProofPath == idProofPath &&
            other.isPrimary == isPrimary;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        bookingId,
        fullName,
        age,
        gender,
        idProofType,
        idProofPath,
        isPrimary,
      ]);
}
