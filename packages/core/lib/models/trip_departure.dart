class TripDeparture {
  TripDeparture.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        tripId = j['trip_id'] as String,
        startDate = DateTime.parse(j['start_date'] as String),
        endDate = DateTime.tryParse(j['end_date'] as String? ?? ''),
        pricePerSeat = (j['price_per_seat'] as num).toDouble(),
        totalSeats = (j['total_seats'] as num).toInt(),
        bookedSeats = (j['booked_seats'] as num? ?? 0).toInt(),
        status = j['status'] as String? ?? 'open';

  final String id;
  final String tripId;
  final DateTime startDate;
  final DateTime? endDate;
  final double pricePerSeat;
  final int totalSeats;
  final int bookedSeats;
  final String status;

  int get remainingSeats => (totalSeats - bookedSeats).clamp(0, totalSeats);
}
