import 'package:supabase_flutter/supabase_flutter.dart';

class AdminService {
  final client = Supabase.instance.client;

  Future<Map<String, int>> getDashboardStats() async {
    final patients = await client
        .from('profiles')
        .select('id')
        .eq('role', 'patient');

    final bookings = await client.from('bookings').select('id');

    final centers = await client.from('diagnostic_centers').select('id');

    final tests = await client.from('medical_tests').select('id');

    return {
      'patients': patients.length,
      'bookings': bookings.length,
      'centers': centers.length,
      'tests': tests.length,
    };
  }
}
