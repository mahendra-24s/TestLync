import 'package:flutter/material.dart';
import '../../../repositories/technician_repository.dart';
import 'package:file_picker/file_picker.dart';
import '../../../repositories/report_upload_repository.dart';

class TechnicianBookingsScreen extends StatefulWidget {
  const TechnicianBookingsScreen({super.key});

  @override
  State<TechnicianBookingsScreen> createState() =>
      _TechnicianBookingsScreenState();
}

class _TechnicianBookingsScreenState extends State<TechnicianBookingsScreen>
    with SingleTickerProviderStateMixin {
  final repository = TechnicianRepository();
  final reportRepository = ReportUploadRepository();
  List<Map<String, dynamic>> bookings = [];

  bool loading = true;

  late TabController tabController;

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 3, vsync: this);

    loadBookings();
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  Future<void> loadBookings() async {
    try {
      final data = await repository.getAssignedBookings();

      if (!mounted) return;

      setState(() {
        bookings = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load bookings: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  DateTime? bookingDate(Map<String, dynamic> booking) {
    final value = booking['booking_date'];

    if (value == null) {
      return null;
    }

    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  bool isToday(Map<String, dynamic> booking) {
    final date = bookingDate(booking);

    if (date == null) {
      return false;
    }

    final now = DateTime.now();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool isUpcoming(Map<String, dynamic> booking) {
    final date = bookingDate(booking);

    if (date == null) {
      return false;
    }

    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    return date.isAfter(today);
  }

  bool isHistory(Map<String, dynamic> booking) {
    final date = bookingDate(booking);

    if (date == null) {
      return false;
    }

    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    return date.isBefore(today);
  }

  List<Map<String, dynamic>> filteredBookings(int tabIndex) {
    if (tabIndex == 0) {
      return bookings.where(isToday).toList();
    }

    if (tabIndex == 1) {
      return bookings.where(isUpcoming).toList();
    }

    return bookings.where(isHistory).toList();
  }

  Future<void> collectSample(Map<String, dynamic> booking) async {
    try {
      await repository.markCollected(booking['id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Sample marked as collected"),
          backgroundColor: Colors.green,
        ),
      );

      await loadBookings();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update booking: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> startTesting(Map<String, dynamic> booking) async {
    try {
      await repository.markTesting(booking['id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Testing started"),
          backgroundColor: Colors.green,
        ),
      );

      await loadBookings();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to start testing: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> uploadReport(Map<String, dynamic> booking) async {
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

      await reportRepository.uploadReport(
        bytes: file.bytes!,
        fileName: file.name,
        bookingId: booking['id'],
      );

      await repository.markReportReady(booking['id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Report uploaded and marked as ready"),
          backgroundColor: Colors.green,
        ),
      );

      await loadBookings();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to upload report: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget buildActionButton(Map<String, dynamic> booking) {
    final status = (booking['status'] ?? '').toString().toLowerCase();

    if (status == 'pending' || status == 'confirmed') {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => collectSample(booking),
          icon: const Icon(Icons.inventory_2),
          label: const Text("Mark Sample Collected"),
        ),
      );
    }

    if (status == 'sample collected') {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => startTesting(booking),
          icon: const Icon(Icons.science),
          label: const Text("Start Testing"),
        ),
      );
    }

    if (status == 'testing') {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => uploadReport(booking),
          icon: const Icon(Icons.upload_file),
          label: const Text("Upload Report"),
        ),
      );
    }

    if (status == 'report ready') {
      return const Chip(
        avatar: Icon(Icons.description, size: 18),
        label: Text("Report Ready"),
      );
    }

    if (status == 'completed') {
      return const Chip(
        avatar: Icon(Icons.check_circle, size: 18),
        label: Text("Completed"),
      );
    }

    if (status == 'cancelled') {
      return const Chip(
        avatar: Icon(Icons.cancel, size: 18),
        label: Text("Cancelled"),
      );
    }

    return Chip(label: Text(booking['status'] ?? 'Unknown'));
  }

  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: DefaultTextStyle.of(context).style,
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bookingCard(Map<String, dynamic> booking) {
    final patient = booking['profiles']?['full_name'] ?? 'Patient';

    final center =
        booking['diagnostic_centers']?['name'] ?? 'Diagnostic Center';

    final addressData = booking['addresses'];

    String address = 'Address not available';

    if (addressData != null) {
      final parts = <String>[];

      if (addressData['address'] != null &&
          addressData['address'].toString().trim().isNotEmpty) {
        parts.add(addressData['address'].toString());
      }

      if (addressData['city'] != null &&
          addressData['city'].toString().trim().isNotEmpty) {
        parts.add(addressData['city'].toString());
      }

      if (addressData['state'] != null &&
          addressData['state'].toString().trim().isNotEmpty) {
        parts.add(addressData['state'].toString());
      }

      if (addressData['pincode'] != null &&
          addressData['pincode'].toString().trim().isNotEmpty) {
        parts.add(addressData['pincode'].toString());
      }

      if (parts.isNotEmpty) {
        address = parts.join(', ');
      }
    }

    final date = booking['booking_date']?.toString() ?? 'Not available';

    final time = booking['booking_time']?.toString() ?? 'Not available';

    final reference =
        booking['booking_reference']?.toString() ?? 'Not available';

    final amount = booking['total_amount']?.toString() ?? '0';

    final vehicle = booking['technician_vehicle_number'] ?? 'Not assigned';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    patient,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            infoRow(Icons.local_hospital, "Center", center),

            infoRow(Icons.location_on, "Address", address),

            infoRow(Icons.calendar_today, "Date", date),

            infoRow(Icons.access_time, "Time", time),

            infoRow(Icons.receipt_long, "Reference", reference),

            infoRow(Icons.currency_rupee, "Amount", "₹$amount"),

            infoRow(Icons.directions_car, "Vehicle", vehicle.toString()),

            const SizedBox(height: 10),

            const Text(
              "Collection Status",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            buildActionButton(booking),
          ],
        ),
      ),
    );
  }

  Widget buildTabContent(int tabIndex) {
    final filtered = filteredBookings(tabIndex);

    if (filtered.isEmpty) {
      String message;

      if (tabIndex == 0) {
        message = "No collections scheduled today";
      } else if (tabIndex == 1) {
        message = "No upcoming collections";
      } else {
        message = "No collection history";
      }

      return RefreshIndicator(
        onRefresh: loadBookings,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Center(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          return bookingCard(filtered[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Collections"),
        actions: [
          IconButton(onPressed: loadBookings, icon: const Icon(Icons.refresh)),
        ],
        bottom: TabBar(
          controller: tabController,
          tabs: const [
            Tab(text: "Today"),
            Tab(text: "Upcoming"),
            Tab(text: "History"),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabController,
        children: [buildTabContent(0), buildTabContent(1), buildTabContent(2)],
      ),
    );
  }
}
