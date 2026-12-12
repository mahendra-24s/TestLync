import 'package:supabase_flutter/supabase_flutter.dart';

class AddressService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getAddresses() async {
    final user = client.auth.currentUser;

    final data = await client
        .from('addresses')
        .select()
        .eq('user_id', user!.id)
        .order('is_default', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }
}
