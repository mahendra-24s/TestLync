import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminBookingService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getBookings() async {
    try {
      final data = await client
          .from('bookings')
          .select('''
          *,
          profiles(full_name),
          diagnostic_centers(name),
          addresses(label)
        ''')
          .order('booking_date', ascending: false);

      for (final booking in data) {
        debugPrint(booking.toString());
      }

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('ADMIN BOOKING ERROR: $e');
      rethrow;
    }
  }

  Future<void> updateStatus(String id, String status) async {
    await client.from('bookings').update({'status': status}).eq('id', id);
  }
}
