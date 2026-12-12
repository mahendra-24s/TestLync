class Report {
  final String id;
  final String reportUrl;
  final String centerName;
  final String bookingDate;

  Report({
    required this.id,
    required this.reportUrl,
    required this.centerName,
    required this.bookingDate,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      reportUrl: json['report_url'],
      centerName: json['bookings']['diagnostic_centers']['name'],
      bookingDate: json['bookings']['booking_date'],
    );
  }
}
