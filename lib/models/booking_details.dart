class BookingDetails {
  final String id;
  final String reference;
  final String status;
  final String paymentStatus;
  final String centerName;
  final String bookingDate;
  final String bookingTime;
  final double amount;
  final String? address;
  final String? technicianName;
  final String? technicianPhone;
  final String? vehicleNumber;

  BookingDetails({
    required this.id,
    required this.reference,
    required this.status,
    required this.paymentStatus,
    required this.centerName,
    required this.bookingDate,
    required this.bookingTime,
    required this.amount,
    this.address,
    this.technicianName,
    this.technicianPhone,
    this.vehicleNumber,
  });

  factory BookingDetails.fromJson(Map<String, dynamic> json) {
    final technician = json['technicians'];

    return BookingDetails(
      id: json['id'],
      reference: json['booking_reference'],
      status: json['status'],
      paymentStatus: json['payment_status'],
      centerName: json['diagnostic_centers']['name'],
      bookingDate: json['booking_date'],
      bookingTime: json['booking_time'],
      amount: (json['total_amount'] as num).toDouble(),
      address: json['addresses']?['label'],
      technicianName: technician?['name'],
      technicianPhone: technician?['phone'],
      vehicleNumber: technician?['vehicle_number'],
    );
  }
}
