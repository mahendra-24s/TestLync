import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class ReportUploadService {
  final client = Supabase.instance.client;

  Future<void> uploadReport({
    required Uint8List bytes,
    required String fileName,
    required String bookingId,
  }) async {
    final path = "reports/$bookingId/$fileName";

    // Upload PDF
    await client.storage
        .from("reports")
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'application/pdf',
          ),
        );

    // Save report information
    await client.from("reports").insert({
      "booking_id": bookingId,
      "file_name": fileName,
      "file_path": path,
      "report_url": path,
      "uploaded_by": client.auth.currentUser!.id,
    });

    // Update booking status
    await client
        .from("bookings")
        .update({"status": "Report Ready"})
        .eq("id", bookingId);
  }
}
