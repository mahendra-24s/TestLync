import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../models/diagnostic_center.dart';
import '../../../../models/medical_test.dart';
import '../../../../repositories/diagnostic_center_repository.dart';
import '../../../../repositories/medical_test_repository.dart';
import '../widgets/welcome_banner.dart';
import '../widgets/diagnostic_center_card.dart';
import '../widgets/medical_test_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../dashboard/widgets/category_list.dart';
import '../../../core/widgets/responsive.dart';
import '../../dashboard/widgets/search_bar_widget.dart';
import '../../dashboard/widgets/upcoming_booking_card.dart';
import '../../../repositories/notification_repository.dart';
import '../../notifications/screens/notifications_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final centerRepository = DiagnosticCenterRepository();
  final testRepository = MedicalTestRepository();
  final notificationRepository = NotificationRepository();
  final supabase = Supabase.instance.client;
  RealtimeChannel? notificationChannel;
  List<DiagnosticCenter> centers = [];
  List<MedicalTest> tests = [];
  final TextEditingController searchController = TextEditingController();

  List<DiagnosticCenter> filteredCenters = [];
  List<MedicalTest> filteredTests = [];
  bool isLoading = true;
  int unreadNotifications = 0;
  @override
  void initState() {
    super.initState();

    loadData();
    loadUnreadNotifications();
    subscribeToNotifications();
  }

  Future<void> loadUnreadNotifications() async {
    try {
      final count = await notificationRepository.getUnreadCount();

      if (!mounted) return;

      setState(() {
        unreadNotifications = count;
      });
    } catch (e) {
      debugPrint("Notification error: $e");
    }
  }

  void subscribeToNotifications() {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    notificationChannel = supabase
        .channel('dashboard-notifications-${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (payload) {
            debugPrint('New notification on dashboard: ${payload.newRecord}');

            loadUnreadNotifications();
          },
        )
        .subscribe();
  }

  Future<void> loadData() async {
    try {
      final fetchedCenters = await centerRepository.getCenters();
      final fetchedTests = await testRepository.getTests();
      setState(() {
        centers = fetchedCenters;
        tests = fetchedTests;

        filteredCenters = fetchedCenters;
        filteredTests = fetchedTests;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());
      setState(() {
        isLoading = false;
      });
    }
  }

  void filterSearch(String value) {
    setState(() {
      filteredCenters = centers.where((center) {
        return center.name.toLowerCase().contains(value.toLowerCase());
      }).toList();

      filteredTests = tests.where((test) {
        return test.name.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  @override
  void dispose() {
    if (notificationChannel != null) {
      supabase.removeChannel(notificationChannel!);
    }

    searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  iconSize: 28,
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );

                    // Refresh unread count when returning
                    loadUnreadNotifications();
                  },
                ),

                if (unreadNotifications > 0)
                  Positioned(
                    right: 4,
                    top: 2,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        unreadNotifications > 99
                            ? '99+'
                            : unreadNotifications.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),

        const WelcomeBanner(name: "Mahendra"),
        const SizedBox(height: 20),
        SearchBarWidget(controller: searchController, onChanged: filterSearch),
        const SizedBox(height: 20),
        const UpcomingBookingCard(),
        const SizedBox(height: 20),
        const SectionTitle(title: "Categories"),
        const CategoryList(),
        const SizedBox(height: 25),
        const Text(
          "Nearby Diagnostic Centers",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Responsive.gridCount(context),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.4,
          ),
          itemCount: filteredCenters.length,
          itemBuilder: (context, index) {
            return DiagnosticCenterCard(center: filteredCenters[index]);
          },
        ),
        const SizedBox(height: 30),
        const Text(
          "Popular Tests",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Responsive.gridCount(context),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
          ),
          itemCount: filteredTests.length,
          itemBuilder: (context, index) {
            return MedicalTestCard(test: filteredTests[index]);
          },
        ),
      ],
    );
  }
}
