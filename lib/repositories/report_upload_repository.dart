import '../core/services/report_upload_service.dart';

class ReportUploadRepository {
  final ReportUploadService _service = ReportUploadService();

  Future<void> uploadReport({
    required dynamic bytes,
    required String fileName,
    required String bookingId,
  }) {
    return _service.uploadReport(
      bytes: bytes,
      fileName: fileName,
      bookingId: bookingId,
    );
  }
}
