import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

const json = {
  'booking_id': 'b1',
  'booking_reference': 'TF-1',
  'payment_id': 'pay_1',
  'amount': 2100,
  'status': 'confirmed',
};

void main() {
  Future<PaymentConfirmationResult> pay(PaymentRepository repo) =>
      repo.confirmSandboxPayment(
          bookingId: 'b1',
          bookingReference: 'TF-1',
          amount: 2100,
          succeed: true);

  test('parses a confirmation', () {
    final result = PaymentConfirmationResult.fromJson(json);
    expect(result.amount, 2100.0);
    expect(result.currency, 'INR');
  });

  test('surfaces server errors', () {
    expect(
        () => PaymentConfirmationResult.fromJson({'error': 'hold expired'}),
        throwsA(isA<PaymentException>()
            .having((e) => e.message, 'message', 'hold expired')));
  });

  test('duplicate calls share one request, retry sends again', () async {
    var calls = 0;
    final gate = Completer<Object?>();
    final repo = PaymentRepository(invoker: (_) {
      calls++;
      return gate.future;
    });
    final both = Future.wait([pay(repo), pay(repo)]);
    expect(calls, 1);
    gate.complete(json);
    await both;
    await pay(repo);
    expect(calls, 2);
  });
}
