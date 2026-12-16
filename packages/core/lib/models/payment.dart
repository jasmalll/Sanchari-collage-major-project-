import 'package:flutter/foundation.dart';

/// A row of `public.payments`.
@immutable
class Payment {
  const Payment({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.gateway,
    this.gatewayOrderId,
    this.gatewayPaymentId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: j['id'] as String,
        bookingId: j['booking_id'] as String,
        userId: j['user_id'] as String,
        gateway: j['gateway'] as String,
        gatewayOrderId: j['gateway_order_id'] as String?,
        gatewayPaymentId: j['gateway_payment_id'] as String?,
        amount: (j['amount'] as num).toDouble(),
        currency: j['currency'] as String? ?? 'INR',
        status: j['status'] as String,
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  final String id;
  final String bookingId;
  final String userId;
  final String gateway;
  final String? gatewayOrderId;
  final String? gatewayPaymentId;
  final double amount;
  final String currency;
  final String status;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'booking_id': bookingId,
        'user_id': userId,
        'gateway': gateway,
        'gateway_order_id': gatewayOrderId,
        'gateway_payment_id': gatewayPaymentId,
        'amount': amount,
        'currency': currency,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };
}
