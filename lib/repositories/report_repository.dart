import '../core/services/report_service.dart';

class ReportRepository {
  final ReportService _service = ReportService();

  Future<List<Map<String, dynamic>>> getReports() {
    return _service.getReports();
  }
}
