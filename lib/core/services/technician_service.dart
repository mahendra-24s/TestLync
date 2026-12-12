import 'package:supabase_flutter/supabase_flutter.dart';

class TechnicianService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getAssignedBookings() async {
    final user = client.auth.currentUser;

    if (user == null) {
      return [];
    }

    // Find the logged-in technician
    final technician = await client
        .from('technicians')
        .select('id, vehicle_number')
        .eq('profile_id', user.id)
        .single();

    final data = await client
        .from('bookings')
        .select('''
          *,
          profiles(full_name),
          diagnostic_centers(name),
          addresses(label,
          address,
          city,
          state,
          pincode)
        ''')
        .eq('technician_id', technician['id'])
        .order('booking_date')
        .order('booking_time');

    final bookings = List<Map<String, dynamic>>.from(data);

    // Add technician vehicle number to every booking
    for (final booking in bookings) {
      booking['technician_vehicle_number'] = technician['vehicle_number'];
    }

    return bookings;
  }

  Future<void> markCollected(String bookingId) async {
    await client
        .from('bookings')
        .update({'status': 'Sample Collected'})
        .eq('id', bookingId);
  }

  Future<void> markTesting(String bookingId) async {
    await client
        .from('bookings')
        .update({'status': 'Testing'})
        .eq('id', bookingId);
  }

  Future<void> markReportReady(String bookingId) async {
    await client
        .from('bookings')
        .update({'status': 'Report Ready'})
        .eq('id', bookingId);
  }
}
