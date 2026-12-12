import 'package:supabase_flutter/supabase_flutter.dart';

class DiagnosticCenterService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getCenters() async {
    final response = await _client
        .from('diagnostic_centers')
        .select()
        .order('rating', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}
