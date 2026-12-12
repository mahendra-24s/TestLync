import 'package:supabase_flutter/supabase_flutter.dart';

class MedicalTestService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getTests() async {
    final data = await client.from('medical_tests').select().order('name');

    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<Map<String, dynamic>>> getTestsByCenter(String centerId) async {
    final data = await client
        .from('medical_tests')
        .select()
        .eq('center_id', centerId)
        .order('name');

    return List<Map<String, dynamic>>.from(data);
  }
}
