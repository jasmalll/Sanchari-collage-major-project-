import 'package:freezed_annotation/freezed_annotation.dart';

part 'organizer_profile.freezed.dart';
part 'organizer_profile.g.dart';

@freezed
abstract class OrganizerProfile with _$OrganizerProfile {
  const factory OrganizerProfile({
    required String id,
    required String userId,
    required String businessName,
    String? description,
    String? contactEmail,
    String? contactPhone,
    String? gstNumber,
    String? panNumber,
    String? city,
    String? state,
    @Default('pending') String verificationStatus,
    String? rejectionReason,
    @Default(0) double commissionRate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _OrganizerProfile;

  factory OrganizerProfile.fromJson(Map<String, dynamic> json) => _$OrganizerProfileFromJson(json);
}
