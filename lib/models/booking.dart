class Booking {
  final String centerId;
  final String centerName;

  final String testId;
  final String testName;

  final double price;

  DateTime? appointmentDate;
  String? appointmentTime;
  String? addressId;

  Booking({
    required this.centerId,
    required this.centerName,
    required this.testId,
    required this.testName,
    required this.price,
    this.appointmentDate,
    this.appointmentTime,
    this.addressId,
  });
}
