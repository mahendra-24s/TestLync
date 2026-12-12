import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../patient/screens/reports_screen.dart';
import '../../../repositories/notification_repository.dart';
import '../../booking/screens/booking_details_screen.dart';
import '../../../models/booking_details.dart';
import '../../../repositories/booking_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final repository = NotificationRepository();
  final supabase = Supabase.instance.client;

  RealtimeChannel? notificationChannel;

  List<Map<String, dynamic>> notifications = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();

    loadNotifications();
    subscribeToNotifications();
  }

  void subscribeToNotifications() {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    notificationChannel = supabase
        .channel('patient-notifications-${user.id}')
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
            debugPrint('New notification received: ${payload.newRecord}');

            loadNotifications();

            if (!mounted) return;

            final title = payload.newRecord['title'] ?? 'New Notification';

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(title.toString()),
                duration: const Duration(seconds: 3),
              ),
            );
          },
        )
        .subscribe();
  }

  Future<void> loadNotifications() async {
    try {
      final data = await repository.getNotifications();

      if (!mounted) return;

      setState(() {
        notifications = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load notifications: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> handleNotificationTap(Map<String, dynamic> notification) async {
    final id = notification['id'];

    // Mark notification as read
    await repository.markAsRead(id);

    if (!mounted) return;

    final title = (notification['title'] ?? '').toString().toLowerCase();

    // Report Ready → Reports
    if (title == 'report ready') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ReportsScreen()),
      );

      if (!mounted) return;

      await loadNotifications();
      return;
    }

    // Booking-related notifications
    final bookingId = notification['booking_id'];

    if (bookingId != null) {
      try {
        final bookingRepository = BookingRepository();

        final bookings = await bookingRepository.getBookings();

        Map<String, dynamic>? selectedBooking;

        for (final booking in bookings) {
          if (booking['id'].toString() == bookingId.toString()) {
            selectedBooking = booking;
            break;
          }
        }

        if (selectedBooking != null && mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookingDetailsScreen(
                booking: BookingDetails.fromJson(selectedBooking!),
              ),
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Unable to open booking: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    if (!mounted) return;

    await loadNotifications();
  }

  Future<void> markAsRead(String id) async {
    await repository.markAsRead(id);

    await loadNotifications();
  }

  String formatDate(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return '';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  void dispose() {
    if (notificationChannel != null) {
      supabase.removeChannel(notificationChannel!);
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        actions: [
          if (notifications.any(
            (notification) => notification['is_read'] == false,
          ))
            TextButton(
              onPressed: () async {
                await repository.markAllAsRead();
                await loadNotifications();
              },
              child: const Text("Mark all read"),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadNotifications,
        child: notifications.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 250),
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_none,
                          size: 70,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 15),
                        Text(
                          "No Notifications",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];

                  final isRead = notification['is_read'] == true;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          isRead
                              ? Icons.notifications_none
                              : Icons.notifications,
                        ),
                      ),
                      title: Text(
                        notification['title'] ?? 'Notification',
                        style: TextStyle(
                          fontWeight: isRead
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 5),
                          Text(notification['message'] ?? ''),
                          const SizedBox(height: 5),
                          Text(
                            formatDate(notification['created_at']),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      onTap: () => handleNotificationTap(notification),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
