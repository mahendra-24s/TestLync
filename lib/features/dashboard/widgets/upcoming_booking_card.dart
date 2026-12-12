import 'package:flutter/material.dart';

import '../../../repositories/booking_repository.dart';
import '../../../models/booking_details.dart';
import '../../booking/screens/booking_details_screen.dart';

class UpcomingBookingCard extends StatefulWidget {
  const UpcomingBookingCard({super.key});

  @override
  State<UpcomingBookingCard> createState() => _UpcomingBookingCardState();
}

class _UpcomingBookingCardState extends State<UpcomingBookingCard> {
  final BookingRepository repository = BookingRepository();

  BookingDetails? booking;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBooking();
  }

  Future<void> loadBooking() async {
    final data = await repository.getUpcomingBooking();

    if (data != null) {
      booking = BookingDetails.fromJson(data);
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox.shrink();
    }

    if (booking == null) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(child: Icon(Icons.calendar_month)),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Upcoming Appointment",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 4),

                  Text(booking!.centerName),

                  Text("${booking!.bookingDate} • ${booking!.bookingTime}"),
                ],
              ),
            ),

            SizedBox(
              width: 90,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingDetailsScreen(booking: booking!),
                    ),
                  );
                },
                child: const Text("View"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
