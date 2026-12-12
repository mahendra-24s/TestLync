import 'package:flutter/material.dart';

import '../../../repositories/admin_booking_repository.dart';
import 'admin_booking_details_screen.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  final repository = AdminBookingRepository();

  List<Map<String, dynamic>> bookings = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    bookings = await repository.getBookings();

    setState(() {
      loading = false;
    });
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case "confirmed":
        return Colors.green;

      case "completed":
        return Colors.blue;

      case "cancelled":
        return Colors.red;

      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookings.isEmpty) {
      return const Center(child: Text("No Bookings"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.calendar_month)),

            title: Text(
              booking['diagnostic_centers']?['name'] ?? 'Unknown Center',
            ),
            onTap: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminBookingDetailsScreen(booking: booking),
                ),
              );

              if (updated == true) {
                loadBookings();
              }
            },

            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Patient : ${booking['profiles']?['full_name'] ?? 'Unknown'}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text("Date : ${booking['booking_date']}"),
                Text("Time : ${booking['booking_time']}"),
                Text("₹${booking['total_amount']}"),
              ],
            ),

            trailing: Chip(
              label: Text(booking['status']),
              backgroundColor: statusColor(booking['status']),
            ),
          ),
        );
      },
    );
  }
}
