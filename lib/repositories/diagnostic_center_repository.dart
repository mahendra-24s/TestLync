import '../core/services/diagnostic_center_service.dart';
import '../models/diagnostic_center.dart';

class DiagnosticCenterRepository {
  final DiagnosticCenterService _service = DiagnosticCenterService();

  Future<List<DiagnosticCenter>> getCenters() async {
    final data = await _service.getCenters();

    return data.map((json) => DiagnosticCenter.fromJson(json)).toList();
  }
}
