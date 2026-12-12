import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../repositories/report_repository.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final repository = ReportRepository();

  List<Map<String, dynamic>> reports = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    try {
      final data = await repository.getReports();

      if (!mounted) return;

      setState(() {
        reports = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load reports: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> viewReport(String signedUrl) async {
    final uri = Uri.parse(signedUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to open report"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reports.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: 70, color: Colors.grey),
            SizedBox(height: 15),
            Text(
              "No Reports Available",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              "Your reports will appear here after testing.",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadReports,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];

          final centerName =
              report['bookings']?['diagnostic_centers']?['name'] ??
              'Diagnostic Center';

          final reportName =
              report['file_name'] ?? report['report_name'] ?? 'Medical Report';

          final reportUrl = report['signed_url'];

          final bookingDate = report['bookings']?['booking_date'] ?? '';

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        child: Icon(Icons.description),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          centerName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const Chip(
                        label: Text(
                          "Ready",
                          style: TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.green,
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  Text(
                    reportName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  if (bookingDate.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      "Test Date: $bookingDate",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: reportUrl == null
                          ? null
                          : () => viewReport(reportUrl),
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("View Report"),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
