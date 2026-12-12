import 'package:flutter/material.dart';
import '../../../repositories/booking_repository.dart';
import '../../../models/booking_details.dart';
import '../../booking/screens/booking_details_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final BookingRepository repository = BookingRepository();

  List<Map<String, dynamic>> bookings = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    final data = await repository.getBookings();

    setState(() {
      bookings = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Bookings")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : bookings.isEmpty
          ? const Center(child: Text("No bookings found"))
          : ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];

                return Card(
                  margin: const EdgeInsets.all(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingDetailsScreen(
                            booking: BookingDetails.fromJson(booking),
                          ),
                        ),
                      );
                    },
                    child: ListTile(
                      title: Text(
                        booking['diagnostic_centers']['name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("📅 Date : ${booking['booking_date']}"),
                            Text("🕒 Time : ${booking['booking_time']}"),

                            const SizedBox(height: 6),

                            Text(
                              "💰 Amount : ₹${booking['total_amount']}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              "📌 Booking Status : ${booking['status']}",
                              style: TextStyle(
                                color: booking['status'] == 'Completed'
                                    ? Colors.green
                                    : booking['status'] == 'Cancelled'
                                    ? Colors.red
                                    : Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              "💳 Payment : ${booking['payment_status']}",
                              style: TextStyle(
                                color: booking['payment_status'] == 'Paid'
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            if (booking['payment_status'] == 'Paid')
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Chip(
                                  avatar: Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  backgroundColor: Colors.green,
                                  label: Text(
                                    "Payment Successful",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),

                            const SizedBox(height: 6),

                            Text(
                              "Reference : ${booking['booking_reference']}",
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
