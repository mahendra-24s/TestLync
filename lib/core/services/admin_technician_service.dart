import 'package:supabase_flutter/supabase_flutter.dart';

class AdminTechnicianService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getTechnicians() async {
    final data = await client
        .from('technicians')
        .select('''
          id,
          name,
          email,
          phone,
          vehicle_number,
          is_available,
          profile_id,
          profiles!technicians_profile_id_fkey(
            full_name,
            role
          )
        ''')
        .eq('profiles.role', 'technician')
        .order('name');

    return List<Map<String, dynamic>>.from(data);
  }

  Future<void> assignTechnician({
    required String bookingId,
    required String technicianId,
  }) async {
    await client
        .from('bookings')
        .update({'technician_id': technicianId})
        .eq('id', bookingId);
  }
}
