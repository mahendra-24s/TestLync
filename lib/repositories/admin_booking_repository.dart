import '../core/services/admin_booking_service.dart';

class AdminBookingRepository {
  final AdminBookingService _service = AdminBookingService();

  Future<List<Map<String, dynamic>>> getBookings() {
    return _service.getBookings();
  }

  Future<void> updateStatus(String id, String status) {
    return _service.updateStatus(id, status);
  }
}
