import '../core/services/technician_profile_service.dart';

class TechnicianProfileRepository {
  final TechnicianProfileService _service = TechnicianProfileService();

  Future<Map<String, dynamic>?> getProfile() {
    return _service.getProfile();
  }
}
