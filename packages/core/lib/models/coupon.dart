import 'package:flutter/foundation.dart';

@immutable
class Coupon {
  const Coupon({
    required this.id,
    required this.code,
    this.description,
    this.discountType = 'percent',
    required this.discountValue,
    this.maxDiscount,
    this.minOrderAmount,
    this.validFrom,
    this.validUntil,
    this.usageLimit,
    this.usedCount = 0,
    this.isActive = true,
    this.createdAt,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'] as String,
      code: json['code'] as String,
      description: json['description'] as String?,
      discountType: json['discount_type'] as String? ?? 'percent',
      discountValue: (json['discount_value'] as num).toDouble(),
      maxDiscount: json['max_discount'] == null ? null : (json['max_discount'] as num).toDouble(),
      minOrderAmount: json['min_order_amount'] == null ? null : (json['min_order_amount'] as num).toDouble(),
      validFrom: json['valid_from'] == null ? null : DateTime.parse(json['valid_from'] as String),
      validUntil: json['valid_until'] == null ? null : DateTime.parse(json['valid_until'] as String),
      usageLimit: json['usage_limit'] == null ? null : (json['usage_limit'] as num).toInt(),
      usedCount: json['used_count'] == null ? 0 : (json['used_count'] as num).toInt(),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String code;
  final String? description;
  final String discountType;
  final double discountValue;
  final double? maxDiscount;
  final double? minOrderAmount;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final int? usageLimit;
  final int usedCount;
  final bool isActive;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'description': description,
      'discount_type': discountType,
      'discount_value': discountValue,
      'max_discount': maxDiscount,
      'min_order_amount': minOrderAmount,
      'valid_from': validFrom?.toIso8601String(),
      'valid_until': validUntil?.toIso8601String(),
      'usage_limit': usageLimit,
      'used_count': usedCount,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  Coupon copyWith({
    String? id,
    String? code,
    ValueGetter<String?>? description,
    String? discountType,
    double? discountValue,
    ValueGetter<double?>? maxDiscount,
    ValueGetter<double?>? minOrderAmount,
    ValueGetter<DateTime?>? validFrom,
    ValueGetter<DateTime?>? validUntil,
    ValueGetter<int?>? usageLimit,
    int? usedCount,
    bool? isActive,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return Coupon(
      id: id ?? this.id,
      code: code ?? this.code,
      description: description != null ? description() : this.description,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      maxDiscount: maxDiscount != null ? maxDiscount() : this.maxDiscount,
      minOrderAmount: minOrderAmount != null ? minOrderAmount() : this.minOrderAmount,
      validFrom: validFrom != null ? validFrom() : this.validFrom,
      validUntil: validUntil != null ? validUntil() : this.validUntil,
      usageLimit: usageLimit != null ? usageLimit() : this.usageLimit,
      usedCount: usedCount ?? this.usedCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Coupon &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.code == code &&
            other.description == description &&
            other.discountType == discountType &&
            other.discountValue == discountValue &&
            other.maxDiscount == maxDiscount &&
            other.minOrderAmount == minOrderAmount &&
            other.validFrom == validFrom &&
            other.validUntil == validUntil &&
            other.usageLimit == usageLimit &&
            other.usedCount == usedCount &&
            other.isActive == isActive &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        code,
        description,
        discountType,
        discountValue,
        maxDiscount,
        minOrderAmount,
        validFrom,
        validUntil,
        usageLimit,
        usedCount,
        isActive,
        createdAt,
      ]);
}
