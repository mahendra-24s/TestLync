import 'package:flutter/material.dart';
import '../../../models/medical_test.dart';

class TestCard extends StatelessWidget {
  final MedicalTest test;
  final VoidCallback onBook;

  const TestCard({super.key, required this.test, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              test.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),

            const SizedBox(height: 8),

            Text("Report in ${test.reportHours} hrs"),

            const SizedBox(height: 15),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "₹${test.price}",
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: onBook,
                    child: const Text("Book Test"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
