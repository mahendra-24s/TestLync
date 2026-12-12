import 'package:flutter/material.dart';
import '../../../models/booking.dart';
import 'address_screen.dart';

class BookingScreen extends StatefulWidget {
  final Booking booking;

  const BookingScreen({super.key, required this.booking});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? selectedDate;
  String? selectedTime;

  final times = const [
    "08:00 AM",
    "09:00 AM",
    "10:00 AM",
    "11:00 AM",
    "02:00 PM",
    "03:00 PM",
    "04:00 PM",
  ];

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Appointment")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.booking.centerName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(widget.booking.testName),

            const SizedBox(height: 8),

            Text(
              "₹${widget.booking.price}",
              style: const TextStyle(fontSize: 20, color: Colors.blue),
            ),

            const SizedBox(height: 30),

            FilledButton(onPressed: pickDate, child: const Text("Select Date")),

            const SizedBox(height: 20),

            if (selectedDate != null)
              Text(
                "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
              ),

            const SizedBox(height: 20),

            DropdownButton<String>(
              isExpanded: true,
              value: selectedTime,
              hint: const Text("Select Time"),
              items: times
                  .map(
                    (time) => DropdownMenuItem(value: time, child: Text(time)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedTime = value;
                });
              },
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (selectedDate == null || selectedTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please select date and time"),
                      ),
                    );
                    return;
                  }

                  widget.booking.appointmentDate = selectedDate;
                  widget.booking.appointmentTime = selectedTime;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddressScreen(booking: widget.booking),
                    ),
                  );
                },
                child: const Text("Continue"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
