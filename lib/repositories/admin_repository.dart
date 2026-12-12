import '../core/services/admin_service.dart';

class AdminRepository {
  final AdminService _service = AdminService();

  Future<Map<String, int>> getDashboardStats() {
    return _service.getDashboardStats();
  }
}
