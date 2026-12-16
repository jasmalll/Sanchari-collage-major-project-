import 'package:flutter/foundation.dart';

@immutable
class OrganizerPayout {
  const OrganizerPayout({
    required this.id,
    required this.organizerId,
    required this.amount,
    this.currency = 'INR',
    this.status = 'pending',
    this.periodStart,
    this.periodEnd,
    this.reference,
    this.paidAt,
    this.createdAt,
  });

  factory OrganizerPayout.fromJson(Map<String, dynamic> json) {
    return OrganizerPayout(
      id: json['id'] as String,
      organizerId: json['organizer_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'INR',
      status: json['status'] as String? ?? 'pending',
      periodStart: json['period_start'] == null ? null : DateTime.parse(json['period_start'] as String),
      periodEnd: json['period_end'] == null ? null : DateTime.parse(json['period_end'] as String),
      reference: json['reference'] as String?,
      paidAt: json['paid_at'] == null ? null : DateTime.parse(json['paid_at'] as String),
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String organizerId;
  final double amount;
  final String currency;
  final String status;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final String? reference;
  final DateTime? paidAt;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'organizer_id': organizerId,
      'amount': amount,
      'currency': currency,
      'status': status,
      'period_start': periodStart?.toIso8601String(),
      'period_end': periodEnd?.toIso8601String(),
      'reference': reference,
      'paid_at': paidAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  OrganizerPayout copyWith({
    String? id,
    String? organizerId,
    double? amount,
    String? currency,
    String? status,
    ValueGetter<DateTime?>? periodStart,
    ValueGetter<DateTime?>? periodEnd,
    ValueGetter<String?>? reference,
    ValueGetter<DateTime?>? paidAt,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return OrganizerPayout(
      id: id ?? this.id,
      organizerId: organizerId ?? this.organizerId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      periodStart: periodStart != null ? periodStart() : this.periodStart,
      periodEnd: periodEnd != null ? periodEnd() : this.periodEnd,
      reference: reference != null ? reference() : this.reference,
      paidAt: paidAt != null ? paidAt() : this.paidAt,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OrganizerPayout &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.organizerId == organizerId &&
            other.amount == amount &&
            other.currency == currency &&
            other.status == status &&
            other.periodStart == periodStart &&
            other.periodEnd == periodEnd &&
            other.reference == reference &&
            other.paidAt == paidAt &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        organizerId,
        amount,
        currency,
        status,
        periodStart,
        periodEnd,
        reference,
        paidAt,
        createdAt,
      ]);
}
