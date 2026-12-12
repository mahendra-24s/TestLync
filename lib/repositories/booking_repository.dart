import '../core/services/booking_service.dart';
import '../models/booking.dart';

class BookingRepository {
  final BookingService _service = BookingService();

  Future<void> createBooking(Booking booking, {String? paymentId}) async {
    await _service.createBooking(booking, paymentId: paymentId);
  }

  Future<List<Map<String, dynamic>>> getBookings() async {
    return await _service.getBookings();
  }

  Future<Map<String, dynamic>?> getUpcomingBooking() async {
    final bookings = await _service.getBookings();

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    Map<String, dynamic>? upcoming;

    for (final booking in bookings) {
      final date = DateTime.parse(booking['booking_date']);

      if (date.isBefore(todayOnly)) {
        continue;
      }

      if (upcoming == null) {
        upcoming = booking;
        continue;
      }

      final currentDate = DateTime.parse(upcoming['booking_date']);

      if (date.isBefore(currentDate)) {
        upcoming = booking;
      }
    }

    return upcoming;
  }

  Future<void> cancelBooking(String bookingId) async {
    await _service.cancelBooking(bookingId);
  }
}
