import 'package:supabase_flutter/supabase_flutter.dart';

class TechnicianProfileService {
  final client = Supabase.instance.client;

  Future<Map<String, dynamic>?> getProfile() async {
    final user = client.auth.currentUser;

    if (user == null) {
      return null;
    }

    // Get technician record
    final technician = await client
        .from('technicians')
        .select(
          'id, name, email, phone, vehicle_number, is_available, profile_id',
        )
        .eq('profile_id', user.id)
        .maybeSingle();

    if (technician == null) {
      return null;
    }

    // Get only columns that actually exist in profiles
    final profile = await client
        .from('profiles')
        .select('full_name, role')
        .eq('id', user.id)
        .maybeSingle();

    return {
      ...technician,

      // Name from profiles, fallback to technicians.name
      'full_name': profile?['full_name'] ?? technician['name'] ?? 'Technician',

      // Email from technicians, fallback to Supabase Auth
      'profile_email': technician['email'] ?? user.email ?? 'Not available',

      // Phone from technicians
      'profile_phone': technician['phone'] ?? 'Not available',
    };
  }
}
