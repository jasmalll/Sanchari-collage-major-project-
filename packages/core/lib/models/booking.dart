import 'package:flutter/foundation.dart';

@immutable
class Booking {
  const Booking({
    required this.id,
    this.bookingRef,
    required this.travelerId,
    required this.tripId,
    required this.departureId,
    this.status = 'pending',
    required this.seats,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.totalAmount = 0,
    this.currency = 'INR',
    this.couponId,
    this.expiresAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      bookingRef: json['booking_ref'] as String?,
      travelerId: json['traveler_id'] as String,
      tripId: json['trip_id'] as String,
      departureId: json['departure_id'] as String,
      status: json['status'] as String? ?? 'pending',
      seats: (json['seats'] as num).toInt(),
      subtotal: json['subtotal'] == null ? 0.0 : (json['subtotal'] as num).toDouble(),
      discountAmount: json['discount_amount'] == null ? 0.0 : (json['discount_amount'] as num).toDouble(),
      taxAmount: json['tax_amount'] == null ? 0.0 : (json['tax_amount'] as num).toDouble(),
      totalAmount: json['total_amount'] == null ? 0.0 : (json['total_amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'INR',
      couponId: json['coupon_id'] as String?,
      expiresAt: json['expires_at'] == null ? null : DateTime.parse(json['expires_at'] as String),
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String? bookingRef;
  final String travelerId;
  final String tripId;
  final String departureId;
  final String status;
  final int seats;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final String currency;
  final String? couponId;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_ref': bookingRef,
      'traveler_id': travelerId,
      'trip_id': tripId,
      'departure_id': departureId,
      'status': status,
      'seats': seats,
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'tax_amount': taxAmount,
      'total_amount': totalAmount,
      'currency': currency,
      'coupon_id': couponId,
      'expires_at': expiresAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  Booking copyWith({
    String? id,
    ValueGetter<String?>? bookingRef,
    String? travelerId,
    String? tripId,
    String? departureId,
    String? status,
    int? seats,
    double? subtotal,
    double? discountAmount,
    double? taxAmount,
    double? totalAmount,
    String? currency,
    ValueGetter<String?>? couponId,
    ValueGetter<DateTime?>? expiresAt,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      bookingRef: bookingRef != null ? bookingRef() : this.bookingRef,
      travelerId: travelerId ?? this.travelerId,
      tripId: tripId ?? this.tripId,
      departureId: departureId ?? this.departureId,
      status: status ?? this.status,
      seats: seats ?? this.seats,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      taxAmount: taxAmount ?? this.taxAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      couponId: couponId != null ? couponId() : this.couponId,
      expiresAt: expiresAt != null ? expiresAt() : this.expiresAt,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Booking &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.bookingRef == bookingRef &&
            other.travelerId == travelerId &&
            other.tripId == tripId &&
            other.departureId == departureId &&
            other.status == status &&
            other.seats == seats &&
            other.subtotal == subtotal &&
            other.discountAmount == discountAmount &&
            other.taxAmount == taxAmount &&
            other.totalAmount == totalAmount &&
            other.currency == currency &&
            other.couponId == couponId &&
            other.expiresAt == expiresAt &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        bookingRef,
        travelerId,
        tripId,
        departureId,
        status,
        seats,
        subtotal,
        discountAmount,
        taxAmount,
        totalAmount,
        currency,
        couponId,
        expiresAt,
        createdAt,
        updatedAt,
      ]);
}
