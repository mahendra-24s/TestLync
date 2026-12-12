import 'package:flutter/material.dart';

class BookingTimeline extends StatelessWidget {
  final String status;

  const BookingTimeline({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = [
      "Booking Created",
      "Confirmed",
      "Sample Collected",
      "Report Ready",
      "Completed",
    ];

    int currentStep = switch (status.toLowerCase()) {
      "pending" => 0,
      "confirmed" => 1,
      "sample collected" => 2,
      "report ready" => 3,
      "completed" => 4,
      _ => 0,
    };

    return Column(
      children: List.generate(steps.length, (index) {
        final completed = index <= currentStep;

        return ListTile(
          leading: Icon(
            completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: completed ? Colors.green : Colors.grey,
          ),
          title: Text(steps[index]),
        );
      }),
    );
  }
}
