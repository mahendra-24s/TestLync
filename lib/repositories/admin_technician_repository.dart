import '../core/services/admin_technician_service.dart';

class AdminTechnicianRepository {
  final AdminTechnicianService _service = AdminTechnicianService();

  Future<List<Map<String, dynamic>>> getTechnicians() {
    return _service.getTechnicians();
  }

  Future<void> assignTechnician({
    required String bookingId,
    required String technicianId,
  }) {
    return _service.assignTechnician(
      bookingId: bookingId,
      technicianId: technicianId,
    );
  }
}
