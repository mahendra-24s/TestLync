import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.orange;

    switch (status.toLowerCase()) {
      case 'completed':
        color = Colors.green;
        break;

      case 'cancelled':
        color = Colors.red;
        break;

      case 'confirmed':
        color = Colors.blue;
        break;
    }

    return Chip(
      backgroundColor: color,
      label: Text(status, style: const TextStyle(color: Colors.white)),
    );
  }
}
