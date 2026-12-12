import 'package:flutter/material.dart';

import 'admin_dashboard_screen.dart';
import 'admin_bookings_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int currentIndex = 0;

  final pages = const [
    AdminDashboardScreen(),
    AdminBookingsScreen(),
    Center(child: Text("Bookings")),
    Center(child: Text("Reports")),
    Center(child: Text("Centers")),
    Center(child: Text("Tests")),
  ];

  final titles = const [
    "Dashboard",
    "Bookings",
    "Reports",
    "Centers",
    "Medical Tests",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin • ${titles[currentIndex]}")),

      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: "Bookings",
          ),
          NavigationDestination(
            icon: Icon(Icons.description),
            label: "Reports",
          ),
          NavigationDestination(
            icon: Icon(Icons.local_hospital),
            label: "Centers",
          ),
          NavigationDestination(icon: Icon(Icons.science), label: "Tests"),
        ],
      ),
    );
  }
}
