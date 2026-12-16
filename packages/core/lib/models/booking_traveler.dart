class BookingTraveler {
  const BookingTraveler({
    required this.id,
    required this.bookingId,
    required this.fullName,
    this.age,
    this.gender,
    this.phone,
    this.emergencyContact,
    this.idDocumentPath,
  });

  factory BookingTraveler.fromJson(Map<String, dynamic> j) => BookingTraveler(
        id: j['id'] as String,
        bookingId: j['booking_id'] as String,
        fullName: j['full_name'] as String,
        age: (j['age'] as num?)?.toInt(),
        gender: j['gender'] as String?,
        phone: j['phone'] as String?,
        emergencyContact: j['emergency_contact'] as String?,
        idDocumentPath: j['id_document_path'] as String?,
      );

  final String id;
  final String bookingId;
  final String fullName;
  final int? age;
  final String? gender;
  final String? phone;
  final String? emergencyContact;
  final String? idDocumentPath;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'booking_id': bookingId,
        'full_name': fullName,
        'age': age,
        'gender': gender,
        'phone': phone,
        'emergency_contact': emergencyContact,
        'id_document_path': idDocumentPath,
      };
}
