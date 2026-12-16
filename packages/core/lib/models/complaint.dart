class Complaint {
  const Complaint({
    required this.id,
    required this.userId,
    this.bookingId,
    required this.subject,
    required this.description,
    required this.status,
    this.assignedAdminId,
    this.resolutionNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Complaint.fromJson(Map<String, dynamic> j) => Complaint(
        id: j['id'] as String,
        userId: j['user_id'] as String,
        bookingId: j['booking_id'] as String?,
        subject: j['subject'] as String,
        description: j['description'] as String,
        status: j['status'] as String,
        assignedAdminId: j['assigned_admin_id'] as String?,
        resolutionNotes: j['resolution_notes'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  final String id;
  final String userId;
  final String? bookingId;
  final String subject;
  final String description;
  final String status;
  final String? assignedAdminId;
  final String? resolutionNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'user_id': userId,
        'booking_id': bookingId,
        'subject': subject,
        'description': description,
        'status': status,
        'assigned_admin_id': assignedAdminId,
        'resolution_notes': resolutionNotes,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
