import 'package:flutter/foundation.dart';

@immutable
class Refund {
  const Refund({
    required this.id,
    required this.paymentId,
    this.bookingId,
    this.razorpayRefundId,
    required this.amount,
    this.status = 'pending',
    this.reason,
    this.createdAt,
    this.processedAt,
  });

  factory Refund.fromJson(Map<String, dynamic> json) {
    return Refund(
      id: json['id'] as String,
      paymentId: json['payment_id'] as String,
      bookingId: json['booking_id'] as String?,
      razorpayRefundId: json['razorpay_refund_id'] as String?,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      reason: json['reason'] as String?,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      processedAt: json['processed_at'] == null ? null : DateTime.parse(json['processed_at'] as String),
    );
  }

  final String id;
  final String paymentId;
  final String? bookingId;
  final String? razorpayRefundId;
  final double amount;
  final String status;
  final String? reason;
  final DateTime? createdAt;
  final DateTime? processedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'payment_id': paymentId,
      'booking_id': bookingId,
      'razorpay_refund_id': razorpayRefundId,
      'amount': amount,
      'status': status,
      'reason': reason,
      'created_at': createdAt?.toIso8601String(),
      'processed_at': processedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  Refund copyWith({
    String? id,
    String? paymentId,
    ValueGetter<String?>? bookingId,
    ValueGetter<String?>? razorpayRefundId,
    double? amount,
    String? status,
    ValueGetter<String?>? reason,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? processedAt,
  }) {
    return Refund(
      id: id ?? this.id,
      paymentId: paymentId ?? this.paymentId,
      bookingId: bookingId != null ? bookingId() : this.bookingId,
      razorpayRefundId: razorpayRefundId != null ? razorpayRefundId() : this.razorpayRefundId,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      reason: reason != null ? reason() : this.reason,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      processedAt: processedAt != null ? processedAt() : this.processedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Refund &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.paymentId == paymentId &&
            other.bookingId == bookingId &&
            other.razorpayRefundId == razorpayRefundId &&
            other.amount == amount &&
            other.status == status &&
            other.reason == reason &&
            other.createdAt == createdAt &&
            other.processedAt == processedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        paymentId,
        bookingId,
        razorpayRefundId,
        amount,
        status,
        reason,
        createdAt,
        processedAt,
      ]);
}
