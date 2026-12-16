import 'package:freezed_annotation/freezed_annotation.dart';

part 'refund.freezed.dart';
part 'refund.g.dart';

@freezed
abstract class Refund with _$Refund {
  const factory Refund({
    required String id,
    required String paymentId,
    String? bookingId,
    String? razorpayRefundId,
    required double amount,
    @Default('pending') String status,
    String? reason,
    DateTime? createdAt,
    DateTime? processedAt,
  }) = _Refund;

  factory Refund.fromJson(Map<String, dynamic> json) => _$RefundFromJson(json);
}
