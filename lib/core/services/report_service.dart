import 'package:supabase_flutter/supabase_flutter.dart';

class ReportService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getReports() async {
    final user = client.auth.currentUser!;

    final data = await client
        .from('reports')
        .select('''
          *,
          bookings!inner(
            patient_id,
            booking_date,
            booking_time,
            booking_reference,
            diagnostic_centers(name)
          )
        ''')
        .eq('bookings.patient_id', user.id)
        .order('uploaded_at', ascending: false);

    final reports = List<Map<String, dynamic>>.from(data);

    for (final report in reports) {
      final filePath = report['file_path'];

      if (filePath != null) {
        try {
          final signedUrl = await client.storage
              .from('reports')
              .createSignedUrl(filePath.toString(), 300);

          report['signed_url'] = signedUrl;
        } catch (e) {
          report['signed_url'] = null;
        }
      }
    }

    return reports;
  }
}
