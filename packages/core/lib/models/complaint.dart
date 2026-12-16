import 'package:freezed_annotation/freezed_annotation.dart';

part 'complaint.freezed.dart';
part 'complaint.g.dart';

@freezed
abstract class Complaint with _$Complaint {
  const factory Complaint({
    required String id,
    String? bookingId,
    required String userId,
    required String subject,
    String? description,
    @Default('open') String status,
    @Default('normal') String priority,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Complaint;

  factory Complaint.fromJson(Map<String, dynamic> json) => _$ComplaintFromJson(json);
}
