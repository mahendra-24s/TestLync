import 'package:flutter/material.dart';

import '../../../repositories/admin_repository.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final repository = AdminRepository();

  Map<String, int> stats = {};

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<void> loadStats() async {
    stats = await repository.getDashboardStats();

    setState(() {
      loading = false;
    });
  }

  Widget statCard(String title, int value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 10),
            Text(
              value.toString(),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(title),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Dashboard",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 25),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              statCard(
                "Patients",
                stats['patients'] ?? 0,
                Icons.people,
                Colors.blue,
              ),
              statCard(
                "Bookings",
                stats['bookings'] ?? 0,
                Icons.calendar_month,
                Colors.green,
              ),
              statCard(
                "Centers",
                stats['centers'] ?? 0,
                Icons.local_hospital,
                Colors.red,
              ),
              statCard(
                "Tests",
                stats['tests'] ?? 0,
                Icons.science,
                Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
