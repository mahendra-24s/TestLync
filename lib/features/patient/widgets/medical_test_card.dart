import 'package:flutter/material.dart';
import '../../../models/medical_test.dart';

class MedicalTestCard extends StatelessWidget {
  final MedicalTest test;

  const MedicalTestCard({super.key, required this.test});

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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text("Report in ${test.reportHours} hrs"),

            const SizedBox(height: 10),

            Text(
              "₹${test.price}",
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 15),

            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: () {}, child: const Text("Book")),
            ),
          ],
        ),
      ),
    );
  }
}
