import 'package:freezed_annotation/freezed_annotation.dart';

part 'organizer_document.freezed.dart';
part 'organizer_document.g.dart';

@freezed
abstract class OrganizerDocument with _$OrganizerDocument {
  const factory OrganizerDocument({
    required String id,
    required String organizerId,
    required String docType,
    required String storagePath,
    @Default('pending') String status,
    String? reviewedBy,
    String? reviewNote,
    DateTime? createdAt,
  }) = _OrganizerDocument;

  factory OrganizerDocument.fromJson(Map<String, dynamic> json) => _$OrganizerDocumentFromJson(json);
}
