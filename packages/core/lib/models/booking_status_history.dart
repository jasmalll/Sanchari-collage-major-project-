class BookingStatusHistory {
  const BookingStatusHistory({
    required this.id,
    required this.bookingId,
    this.fromStatus,
    required this.toStatus,
    this.changedBy,
    this.remarks,
    required this.createdAt,
  });

  factory BookingStatusHistory.fromJson(Map<String, dynamic> j) => BookingStatusHistory(
        id: j['id'] as String,
        bookingId: j['booking_id'] as String,
        fromStatus: j['from_status'] as String?,
        toStatus: j['to_status'] as String,
        changedBy: j['changed_by'] as String?,
        remarks: j['remarks'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  final String id;
  final String bookingId;
  final String? fromStatus;
  final String toStatus;
  final String? changedBy;
  final String? remarks;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'booking_id': bookingId,
        'from_status': fromStatus,
        'to_status': toStatus,
        'changed_by': changedBy,
        'remarks': remarks,
        'created_at': createdAt.toIso8601String(),
      };
}
