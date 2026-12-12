import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final client = Supabase.instance.client;

  Future<Map<String, dynamic>> getProfile() async {
    final user = client.auth.currentUser;

    final data = await client
        .from('profiles')
        .select()
        .eq('id', user!.id)
        .single();

    return data;
  }
}
