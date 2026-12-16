import 'package:flutter/foundation.dart';

@immutable
class Payment {
  const Payment({
    required this.id,
    required this.bookingId,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    required this.amount,
    this.currency = 'INR',
    this.status = 'created',
    this.method,
    this.createdAt,
    this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      bookingId: json['booking_id'] as String,
      razorpayOrderId: json['razorpay_order_id'] as String?,
      razorpayPaymentId: json['razorpay_payment_id'] as String?,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'INR',
      status: json['status'] as String? ?? 'created',
      method: json['method'] as String?,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String bookingId;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final double amount;
  final String currency;
  final String status;
  final String? method;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_id': bookingId,
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'amount': amount,
      'currency': currency,
      'status': status,
      'method': method,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  Payment copyWith({
    String? id,
    String? bookingId,
    ValueGetter<String?>? razorpayOrderId,
    ValueGetter<String?>? razorpayPaymentId,
    double? amount,
    String? currency,
    String? status,
    ValueGetter<String?>? method,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return Payment(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      razorpayOrderId: razorpayOrderId != null ? razorpayOrderId() : this.razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId != null ? razorpayPaymentId() : this.razorpayPaymentId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      method: method != null ? method() : this.method,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Payment &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.bookingId == bookingId &&
            other.razorpayOrderId == razorpayOrderId &&
            other.razorpayPaymentId == razorpayPaymentId &&
            other.amount == amount &&
            other.currency == currency &&
            other.status == status &&
            other.method == method &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        bookingId,
        razorpayOrderId,
        razorpayPaymentId,
        amount,
        currency,
        status,
        method,
        createdAt,
        updatedAt,
      ]);
}
