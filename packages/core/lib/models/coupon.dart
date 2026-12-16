import 'package:freezed_annotation/freezed_annotation.dart';

part 'coupon.freezed.dart';
part 'coupon.g.dart';

@freezed
abstract class Coupon with _$Coupon {
  const factory Coupon({
    required String id,
    required String code,
    String? description,
    @Default('percent') String discountType,
    required double discountValue,
    double? maxDiscount,
    double? minOrderAmount,
    DateTime? validFrom,
    DateTime? validUntil,
    int? usageLimit,
    @Default(0) int usedCount,
    @Default(true) bool isActive,
    DateTime? createdAt,
  }) = _Coupon;

  factory Coupon.fromJson(Map<String, dynamic> json) => _$CouponFromJson(json);
}
