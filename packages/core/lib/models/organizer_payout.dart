import 'package:freezed_annotation/freezed_annotation.dart';

part 'organizer_payout.freezed.dart';
part 'organizer_payout.g.dart';

@freezed
abstract class OrganizerPayout with _$OrganizerPayout {
  const factory OrganizerPayout({
    required String id,
    required String organizerId,
    required double amount,
    @Default('INR') String currency,
    @Default('pending') String status,
    DateTime? periodStart,
    DateTime? periodEnd,
    String? reference,
    DateTime? paidAt,
    DateTime? createdAt,
  }) = _OrganizerPayout;

  factory OrganizerPayout.fromJson(Map<String, dynamic> json) => _$OrganizerPayoutFromJson(json);
}
