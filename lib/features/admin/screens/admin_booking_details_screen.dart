import 'package:flutter/material.dart';
//import 'package:flutter/foundation.dart';
import '../../../repositories/admin_booking_repository.dart';
import 'package:file_picker/file_picker.dart';
import '../../../repositories/report_upload_repository.dart';
import '../../../repositories/admin_technician_repository.dart';

class AdminBookingDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> booking;

  const AdminBookingDetailsScreen({super.key, required this.booking});

  @override
  State<AdminBookingDetailsScreen> createState() =>
      _AdminBookingDetailsScreenState();
}

class _AdminBookingDetailsScreenState extends State<AdminBookingDetailsScreen> {
  final repository = AdminBookingRepository();
  final reportRepository = ReportUploadRepository();

  bool loading = false;
  final technicianRepository = AdminTechnicianRepository();

  List<Map<String, dynamic>> technicians = [];

  String? selectedTechnicianId;
  bool loadingTechnicians = true;
  bool assigningTechnician = false;

  @override
  void initState() {
    super.initState();
    loadTechnicians();
  }

  Future<void> loadTechnicians() async {
    try {
      final data = await technicianRepository.getTechnicians();

      if (!mounted) return;

      setState(() {
        technicians = data;
        loadingTechnicians = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingTechnicians = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load technicians: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> assignTechnician() async {
    if (selectedTechnicianId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a technician")),
      );
      return;
    }

    setState(() {
      assigningTechnician = true;
    });

    try {
      await technicianRepository.assignTechnician(
        bookingId: widget.booking['id'],
        technicianId: selectedTechnicianId!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Technician assigned successfully")),
      );

      setState(() {
        assigningTechnician = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        assigningTechnician = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to assign technician: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> updateStatus(String status) async {
    setState(() {
      loading = true;
    });

    await repository.updateStatus(widget.booking['id'], status);

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Status updated to $status")));

    Navigator.pop(context, true);
  }

  Future<void> uploadReport() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result == null) return;

      final file = result.files.first;

      if (file.bytes == null) {
        throw Exception("Could not read PDF file");
      }

      debugPrint("Selected file: ${file.name}");
      debugPrint("File size: ${file.bytes!.length}");

      await reportRepository.uploadReport(
        bytes: file.bytes!,
        fileName: file.name,
        bookingId: widget.booking['id'],
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Uploaded Successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint("ADMIN REPORT ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget statusButton(String status) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: loading ? null : () => updateStatus(status),
        child: Text(status),
      ),
    );
  }

  Widget _buildStatusActions(String? currentStatus) {
    final status = (currentStatus ?? '').toLowerCase();

    if (status == 'pending') {
      return Column(
        children: [
          statusButton("Confirmed"),
          const SizedBox(height: 12),
          statusButton("Cancelled"),
        ],
      );
    }

    if (status == 'confirmed') {
      return Column(
        children: [
          const Text(
            "Waiting for technician to collect the sample.",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          statusButton("Cancelled"),
        ],
      );
    }

    if (status == 'sample collected') {
      return Column(
        children: [
          statusButton("Testing"),
          const SizedBox(height: 12),
          statusButton("Cancelled"),
        ],
      );
    }

    if (status == 'testing') {
      return Column(
        children: [
          const Text(
            "Sample is currently being tested.",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: uploadReport,
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload Report PDF"),
            ),
          ),
        ],
      );
    }

    if (status == 'report ready') {
      return Column(
        children: [
          const Text(
            "Report uploaded successfully.",
            style: TextStyle(color: Colors.green),
          ),
          const SizedBox(height: 12),
          statusButton("Completed"),
        ],
      );
    }

    if (status == 'completed') {
      return const Chip(
        avatar: Icon(Icons.check_circle),
        label: Text("Completed"),
      );
    }

    if (status == 'cancelled') {
      return const Chip(avatar: Icon(Icons.cancel), label: Text("Cancelled"));
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    return Scaffold(
      appBar: AppBar(title: const Text("Booking Details")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Text(
              booking['diagnostic_centers']['name'],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Text("Booking Date : ${booking['booking_date']}"),
            Text("Booking Time : ${booking['booking_time']}"),
            Text("Amount : ₹${booking['total_amount']}"),

            const SizedBox(height: 25),

            const Text(
              "Assign Technician",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            if (loadingTechnicians)
              const Center(child: CircularProgressIndicator())
            else if (technicians.isEmpty)
              const Text(
                "No technicians available",
                style: TextStyle(color: Colors.red),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: selectedTechnicianId,
                decoration: const InputDecoration(
                  labelText: "Select Technician",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.engineering),
                ),
                items: technicians.map((technician) {
                  return DropdownMenuItem<String>(
                    value: technician['id'].toString(),
                    child: Text(
                      '${technician['profiles']?['full_name'] ?? technician['name'] ?? 'Unknown'}'
                      ' - ${technician['vehicle_number'] ?? 'No Vehicle'}',
                    ),
                  );
                }).toList(),
                onChanged: assigningTechnician
                    ? null
                    : (value) {
                        setState(() {
                          selectedTechnicianId = value;
                        });
                      },
              ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed:
                    assigningTechnician ||
                        loadingTechnicians ||
                        selectedTechnicianId == null
                    ? null
                    : assignTechnician,
                icon: assigningTechnician
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.person_add),
                label: Text(
                  assigningTechnician ? "Assigning..." : "Assign Technician",
                ),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              "Current Status : ${booking['status']}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 25),

            _buildStatusActions(booking['status']),
          ],
        ),
      ),
    );
  }
}
