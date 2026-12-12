import '../core/services/technician_service.dart';

class TechnicianRepository {
  final TechnicianService _service = TechnicianService();

  Future<List<Map<String, dynamic>>> getAssignedBookings() {
    return _service.getAssignedBookings();
  }

  Future<void> markCollected(String bookingId) {
    return _service.markCollected(bookingId);
  }

  Future<void> markTesting(String bookingId) async {
    await _service.markTesting(bookingId);
  }

  Future<void> markReportReady(String bookingId) {
    return _service.markReportReady(bookingId);
  }
}
