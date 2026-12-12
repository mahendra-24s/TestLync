import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/services/profile_service.dart';
import '../models/profile.dart';

class ProfileRepository {
  final ProfileService _service = ProfileService();

  Future<UserProfile> getProfile() async {
    final data = await _service.getProfile();

    final email = Supabase.instance.client.auth.currentUser?.email ?? '';

    return UserProfile.fromJson(data, email);
  }
}
