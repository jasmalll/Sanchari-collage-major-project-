import 'package:flutter/foundation.dart';

@immutable
class OrganizerDocument {
  const OrganizerDocument({
    required this.id,
    required this.organizerId,
    required this.docType,
    required this.storagePath,
    this.status = 'pending',
    this.reviewedBy,
    this.reviewNote,
    this.createdAt,
  });

  factory OrganizerDocument.fromJson(Map<String, dynamic> json) {
    return OrganizerDocument(
      id: json['id'] as String,
      organizerId: json['organizer_id'] as String,
      docType: json['doc_type'] as String,
      storagePath: json['storage_path'] as String,
      status: json['status'] as String? ?? 'pending',
      reviewedBy: json['reviewed_by'] as String?,
      reviewNote: json['review_note'] as String?,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String organizerId;
  final String docType;
  final String storagePath;
  final String status;
  final String? reviewedBy;
  final String? reviewNote;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'organizer_id': organizerId,
      'doc_type': docType,
      'storage_path': storagePath,
      'status': status,
      'reviewed_by': reviewedBy,
      'review_note': reviewNote,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  OrganizerDocument copyWith({
    String? id,
    String? organizerId,
    String? docType,
    String? storagePath,
    String? status,
    ValueGetter<String?>? reviewedBy,
    ValueGetter<String?>? reviewNote,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return OrganizerDocument(
      id: id ?? this.id,
      organizerId: organizerId ?? this.organizerId,
      docType: docType ?? this.docType,
      storagePath: storagePath ?? this.storagePath,
      status: status ?? this.status,
      reviewedBy: reviewedBy != null ? reviewedBy() : this.reviewedBy,
      reviewNote: reviewNote != null ? reviewNote() : this.reviewNote,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OrganizerDocument &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.organizerId == organizerId &&
            other.docType == docType &&
            other.storagePath == storagePath &&
            other.status == status &&
            other.reviewedBy == reviewedBy &&
            other.reviewNote == reviewNote &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        organizerId,
        docType,
        storagePath,
        status,
        reviewedBy,
        reviewNote,
        createdAt,
      ]);
}
