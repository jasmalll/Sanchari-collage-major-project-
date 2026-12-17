import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_config.dart';
import '../services/supabase_service.dart';

class PaymentException implements Exception {
  const PaymentException(this.message);
  final String message;

  @override
  String toString() => message;
}

class PaymentConfirmationResult {
  const PaymentConfirmationResult({
    required this.bookingId,
    required this.bookingReference,
    required this.paymentId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.paidAt,
  });

  /// Throws [PaymentException] unless the response is a confirmed booking.
  factory PaymentConfirmationResult.fromJson(Object? json) {
    if (json
        case {
          'booking_id': final String bookingId,
          'booking_reference': final String reference,
          'payment_id': final String paymentId,
          'amount': final num amount,
          'status': 'confirmed',
        }) {
      return PaymentConfirmationResult(
        bookingId: bookingId,
        bookingReference: reference,
        paymentId: paymentId,
        amount: amount.toDouble(),
        currency: json['currency'] as String? ?? 'INR',
        status: 'confirmed',
        paidAt: DateTime.tryParse(json['paid_at'] as String? ?? '') ??
            DateTime.now(),
      );
    }
    final error = json is Map ? json['error'] : null;
    throw PaymentException(
        error is String ? error : 'Payment could not be verified.');
  }

  final String bookingId;
  final String bookingReference;
  final String paymentId;
  final double amount;
  final String currency;
  final String status;
  final DateTime paidAt;
}

typedef PaymentInvoker = Future<Object?> Function(Map<String, dynamic> body);

/// Sandbox payments only. With an [invoker] the server records the outcome;
/// without one the result is simulated and nothing is written.
class PaymentRepository {
  PaymentRepository({this.invoker});

  final PaymentInvoker? invoker;
  final Map<String, Future<PaymentConfirmationResult>> _pending = {};

  bool get isSimulated => invoker == null;

  /// Concurrent calls for one booking share a single request.
  Future<PaymentConfirmationResult> confirmSandboxPayment({
    required String bookingId,
    required String bookingReference,
    required double amount,
    required bool succeed,
  }) =>
      _pending[bookingId] ??= _confirm(bookingId, bookingReference, amount,
              succeed)
          .whenComplete(() {
        _pending.remove(bookingId);
      });

  Future<PaymentConfirmationResult> _confirm(
      String id, String reference, double amount, bool succeed) async {
    final send = invoker;
    if (send != null) {
      return PaymentConfirmationResult.fromJson(await send(
          {'booking_id': id, 'outcome': succeed ? 'success' : 'failure'}));
    }
    if (!succeed) {
      throw const PaymentException('The sandbox payment was declined.');
    }
    return PaymentConfirmationResult(
      bookingId: id,
      bookingReference: reference,
      paymentId: 'sim_$id',
      amount: amount,
      currency: 'INR',
      status: 'confirmed',
      paidAt: DateTime.now(),
    );
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  if (EnvConfig.paymentFunction.isEmpty) return PaymentRepository();
  final client = ref.watch(supabaseClientProvider);
  return PaymentRepository(invoker: (body) async {
    try {
      final response = await client.functions
          .invoke(EnvConfig.paymentFunction, body: body);
      return response.data;
    } on FunctionException catch (e) {
      return e.details;
    }
  });
});
