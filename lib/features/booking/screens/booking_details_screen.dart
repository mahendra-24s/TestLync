import 'package:flutter/material.dart';
import '../../../models/booking_details.dart';
import '../widgets/booking_timeline.dart';
import '../../../repositories/booking_repository.dart';
import '../../../core/widgets/status_badge.dart';
import 'package:url_launcher/url_launcher.dart';

class BookingDetailsScreen extends StatelessWidget {
  final BookingDetails booking;

  final BookingRepository repository = BookingRepository();

  BookingDetailsScreen({super.key, required this.booking});

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'confirmed':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  Future<void> callTechnician(BuildContext context, String phone) async {
    final uri = Uri.parse('tel:$phone');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unable to make a phone call")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Booking Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.centerName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    _infoRow("Booking Reference", booking.reference),

                    _infoRow("Date", booking.bookingDate),

                    _infoRow("Time", booking.bookingTime),

                    _infoRow("Amount", "₹${booking.amount}"),

                    _infoRow("Payment", booking.paymentStatus),

                    const SizedBox(height: 20),

                    StatusBadge(status: booking.status),

                    const SizedBox(height: 20),

                    const Text(
                      "Booking Progress",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    BookingTimeline(status: booking.status),

                    const SizedBox(height: 25),

                    const Text(
                      "Technician Details",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: booking.technicianName == null
                            ? const Row(
                                children: [
                                  Icon(Icons.engineering, color: Colors.grey),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      "Technician has not been assigned yet.",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _infoRow(
                                    "Technician",
                                    booking.technicianName!,
                                  ),
                                  _infoRow(
                                    "Phone",
                                    booking.technicianPhone ?? "Not available",
                                  ),
                                  _infoRow(
                                    "Vehicle",
                                    booking.vehicleNumber ?? "Not available",
                                  ),

                                  if (booking.technicianPhone != null &&
                                      booking.technicianPhone!
                                          .trim()
                                          .isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: FilledButton.icon(
                                          onPressed: () => callTechnician(
                                            context,
                                            booking.technicianPhone!,
                                          ),
                                          icon: const Icon(Icons.phone),
                                          label: const Text("Call Technician"),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      "Collection Address",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on, color: Colors.red),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                booking.address ?? "Address not available",
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.cancel),
                        label: const Text("Cancel Booking"),
                        onPressed:
                            booking.status == "Cancelled" ||
                                booking.status == "Completed"
                            ? null
                            : () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Cancel Booking"),
                                    content: const Text(
                                      "Are you sure you want to cancel this booking?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text("No"),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text("Yes"),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  await repository.cancelBooking(booking.id);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Booking cancelled successfully",
                                        ),
                                      ),
                                    );

                                    Navigator.pop(context);
                                  }
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}
