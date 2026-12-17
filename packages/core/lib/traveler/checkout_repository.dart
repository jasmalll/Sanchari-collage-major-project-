import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/sanchari_failure.dart';
import '../services/supabase_service.dart';

/// One traveler, shaped like the elements of `reserve_seats_atomic.p_travelers`.
class TravelerInput {
  const TravelerInput({
    required this.fullName,
    required this.age,
    required this.gender,
    required this.phone,
    this.emergencyContact,
  });

  final String fullName;
  final int age;
  final String gender;
  final String phone;
  final String? emergencyContact;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'full_name': fullName.trim(),
        'age': age,
        'gender': gender,
        'phone': phone.trim(),
        'emergency_contact': (emergencyContact?.trim().isEmpty ?? true)
            ? null
            : emergencyContact!.trim(),
      };
}

int _paise(num rupees) => (rupees * 100).round();

/// Client-side preview of the pricing in `reserve_seats_atomic`: 5% GST on the
/// discounted subtotal. The server's figures are authoritative.
class FareBreakdown {
  factory FareBreakdown({
    required num unitPrice,
    required int seats,
    num discount = 0,
  }) {
    final subtotal = _paise(unitPrice) * seats;
    final off = min(_paise(discount), subtotal);
    final tax = ((subtotal - off) * 5 + 50) ~/ 100;
    return FareBreakdown._(
        subtotal / 100, off / 100, tax / 100, (subtotal - off + tax) / 100);
  }

  const FareBreakdown._(this.subtotal, this.discount, this.tax, this.total);

  final double subtotal;
  final double discount;
  final double tax;
  final double total;
}

class CouponValidationResult {
  const CouponValidationResult({
    required this.couponId,
    required this.code,
    required this.discountAmount,
    required this.finalSubtotal,
    required this.message,
  });

  final String couponId;
  final String code;
  final double discountAmount;
  final double finalSubtotal;
  final String message;
}

/// Applies the same rules, in the same order, as `reserve_seats_atomic`.
/// [row] is a `public.coupons` row. Throws [FormatException] with a message
/// that can be shown to the traveler.
CouponValidationResult evaluateCoupon(
  Map<String, dynamic> row, {
  required num subtotal,
  required int userRedemptions,
  required DateTime now,
}) {
  num? number(String key) => row[key] as num?;
  DateTime? date(String key) =>
      DateTime.tryParse(row[key] as String? ?? '');

  if (row['is_active'] != true) {
    throw const FormatException('Invalid or inactive coupon code.');
  }
  final from = date('valid_from');
  final until = date('valid_until');
  if ((from != null && now.isBefore(from)) ||
      (until != null && now.isAfter(until))) {
    throw const FormatException('This coupon is expired or not yet active.');
  }
  final subtotalPaise = _paise(subtotal);
  final minOrder = number('min_order_amount');
  if (minOrder != null && subtotalPaise < _paise(minOrder)) {
    final shown = minOrder == minOrder.roundToDouble()
        ? minOrder.toStringAsFixed(0)
        : minOrder.toStringAsFixed(2);
    throw FormatException('This coupon needs a minimum order of ₹$shown.');
  }
  final limit = number('usage_limit');
  if (limit != null && (number('used_count') ?? 0) >= limit) {
    throw const FormatException('This coupon has reached its usage limit.');
  }
  final perUser = number('per_user_limit');
  if (perUser != null && userRedemptions >= perUser) {
    throw const FormatException(
        'You have already used this coupon the maximum number of times.');
  }

  final value = number('discount_value') ?? 0;
  // The database function treats every type except 'percentage' as flat.
  var discount = _paise(value);
  if (row['discount_type'] == 'percentage') {
    // value is held in hundredths of a percent, so round half up on 10000.
    discount = (subtotalPaise * _paise(value) + 5000) ~/ 10000;
    final cap = number('max_discount_amount');
    if (cap != null) discount = min(discount, _paise(cap));
  }
  discount = min(discount, subtotalPaise);

  final code = row['code'] as String;
  return CouponValidationResult(
    couponId: row['id'] as String,
    code: code,
    discountAmount: discount / 100,
    finalSubtotal: (subtotalPaise - discount) / 100,
    message: '$code applied',
  );
}

class BookingHoldResult {
  const BookingHoldResult({
    required this.bookingId,
    required this.bookingReference,
    required this.totalAmount,
    required this.currency,
    required this.holdExpiresAt,
    required this.status,
    this.subtotalAmount,
    this.discountAmount,
    this.taxAmount,
  });

  factory BookingHoldResult.fromJson(Map<String, dynamic> j) =>
      BookingHoldResult(
        bookingId: j['booking_id'] as String,
        bookingReference: j['booking_reference'] as String,
        totalAmount: (j['total_amount'] as num).toDouble(),
        currency: j['currency'] as String? ?? 'INR',
        holdExpiresAt:
            DateTime.tryParse(j['hold_expires_at'] as String? ?? ''),
        status: j['status'] as String,
        subtotalAmount: (j['subtotal_amount'] as num?)?.toDouble(),
        discountAmount: (j['discount_amount'] as num?)?.toDouble(),
        taxAmount: (j['tax_amount'] as num?)?.toDouble(),
      );

  final String bookingId;
  final String bookingReference;
  final double totalAmount;
  final String currency;
  final DateTime? holdExpiresAt;
  final String status;

  /// Null when the server replays an earlier booking for the same key.
  final double? subtotalAmount;
  final double? discountAmount;
  final double? taxAmount;

  bool isHeldAt(DateTime now) =>
      status == 'pending_payment' &&
      holdExpiresAt != null &&
      holdExpiresAt!.isAfter(now);
}

/// Random key identifying one checkout attempt.
String newIdempotencyKey() {
  final random = Random.secure();
  return List.generate(
      16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

class CheckoutRepository {
  CheckoutRepository(this._client);
  final SupabaseClient _client;

  /// Coupons are not tied to a trip in the live schema, so [tripId] does not
  /// narrow the lookup.
  Future<CouponValidationResult> validateCoupon({
    required String code,
    required String tripId,
    required num subtotal,
  }) async {
    final entered = code.trim();
    const invalid = FormatException('Invalid or expired coupon code.');
    // '*' is a LIKE wildcard in PostgREST and cannot be escaped.
    if (entered.isEmpty || entered.contains('*')) throw invalid;
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const SanchariFailure('Please sign in to use a coupon.');
    }
    final pattern = entered.replaceAllMapped(
        RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
    try {
      final rows = await _client
          .from('coupons')
          .select()
          .ilike('code', pattern)
          .limit(1);
      if (rows.isEmpty) throw invalid;
      final used = await _client
          .from('coupon_redemptions')
          .select('id')
          .eq('coupon_id', rows.first['id'] as String)
          .eq('user_id', userId);
      return evaluateCoupon(rows.first,
          subtotal: subtotal,
          userRedemptions: used.length,
          now: DateTime.now());
    } on FormatException {
      rethrow;
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }

  /// Calls `reserve_seats_atomic`, which locks the departure, prices the
  /// booking and inserts the travelers. It derives the trip from the departure
  /// and the seat count from the traveler list.
  Future<BookingHoldResult> createBookingHold({
    required String tripId,
    required String departureId,
    required int seatsCount,
    required List<TravelerInput> travelers,
    String? couponCode,
    required String idempotencyKey,
  }) async {
    if (seatsCount < 1 || seatsCount != travelers.length) {
      throw ArgumentError.value(
          seatsCount, 'seatsCount', 'must match the number of travelers');
    }
    try {
      final result = await _client.rpc<Map<String, dynamic>>(
        'reserve_seats_atomic',
        params: <String, dynamic>{
          'p_departure_id': departureId,
          'p_travelers': [for (final t in travelers) t.toJson()],
          'p_idempotency_key': idempotencyKey,
          'p_coupon_code': couponCode,
        },
      );
      return BookingHoldResult.fromJson(result);
    } catch (e) {
      throw SanchariFailure.from(e);
    }
  }
}

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
    (ref) => CheckoutRepository(ref.watch(supabaseClientProvider)));
