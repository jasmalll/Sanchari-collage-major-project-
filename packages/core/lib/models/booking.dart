class Booking {
  const Booking({
    required this.id,
    required this.bookingReference,
    required this.userId,
    required this.tripId,
    required this.departureId,
    required this.organizerId,
    required this.seatsCount,
    required this.unitPrice,
    required this.subtotalAmount,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.currency,
    this.couponId,
    required this.status,
    this.holdExpiresAt,
    this.idempotencyKey,
    this.cancellationReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        bookingReference: j['booking_reference'] as String,
        userId: j['user_id'] as String,
        tripId: j['trip_id'] as String,
        departureId: j['departure_id'] as String,
        organizerId: j['organizer_id'] as String,
        seatsCount: (j['seats_count'] as num).toInt(),
        unitPrice: (j['unit_price'] as num).toDouble(),
        subtotalAmount: (j['subtotal_amount'] as num).toDouble(),
        discountAmount: (j['discount_amount'] as num).toDouble(),
        taxAmount: (j['tax_amount'] as num).toDouble(),
        totalAmount: (j['total_amount'] as num).toDouble(),
        currency: j['currency'] as String,
        couponId: j['coupon_id'] as String?,
        status: j['status'] as String,
        holdExpiresAt: DateTime.tryParse(j['hold_expires_at'] as String? ?? ''),
        idempotencyKey: j['idempotency_key'] as String?,
        cancellationReason: j['cancellation_reason'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  final String id;
  final String bookingReference;
  final String userId;
  final String tripId;
  final String departureId;
  final String organizerId;
  final int seatsCount;
  final double unitPrice;
  final double subtotalAmount;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final String currency;
  final String? couponId;
  final String status;
  final DateTime? holdExpiresAt;
  final String? idempotencyKey;
  final String? cancellationReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'booking_reference': bookingReference,
        'user_id': userId,
        'trip_id': tripId,
        'departure_id': departureId,
        'organizer_id': organizerId,
        'seats_count': seatsCount,
        'unit_price': unitPrice,
        'subtotal_amount': subtotalAmount,
        'discount_amount': discountAmount,
        'tax_amount': taxAmount,
        'total_amount': totalAmount,
        'currency': currency,
        'coupon_id': couponId,
        'status': status,
        'hold_expires_at': holdExpiresAt?.toIso8601String(),
        'idempotency_key': idempotencyKey,
        'cancellation_reason': cancellationReason,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
