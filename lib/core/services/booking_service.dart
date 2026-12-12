import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/booking.dart';
import 'package:flutter/foundation.dart';

class BookingService {
  final client = Supabase.instance.client;

  Future<void> createBooking(
    Booking booking, {
    String? paymentId,
    String paymentMethod = 'Razorpay',
  }) async {
    final user = client.auth.currentUser;

    await client.from('bookings').insert({
      'patient_id': user!.id,
      'center_id': booking.centerId,
      'address_id': booking.addressId,
      'booking_date': booking.appointmentDate?.toIso8601String().split('T')[0],
      'booking_time': booking.appointmentTime,

      // Booking workflow
      'status': 'Pending',

      // Amount
      'total_amount': booking.price,

      // Payment
      'payment_status': 'Paid',
      'payment_method': paymentMethod,
      'payment_id': paymentId,
      'paid_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getBookings() async {
    final user = client.auth.currentUser;

    final data = await client
        .from('bookings')
        .select('''
        *,
        diagnostic_centers(name),
        addresses(label),
        technicians(name, phone, vehicle_number)
        ''')
        .eq('patient_id', user!.id)
        .neq('status', 'Cancelled')
        .order('booking_date')
        .order('booking_time');

    final bookings = List<Map<String, dynamic>>.from(data);

    for (final b in bookings) {
      debugPrint(
        "${b['booking_date']} ${b['booking_time']} - ${b['diagnostic_centers']['name']}",
      );
    }

    return bookings;
  }

  Future<void> cancelBooking(String bookingId) async {
    await client
        .from('bookings')
        .update({
          'status': 'Cancelled',
          'cancelled_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId);
  }
}
