import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final user = client.auth.currentUser;

    if (user == null) {
      return [];
    }

    final data = await client
        .from('notifications')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(data);
  }

  Future<int> getUnreadCount() async {
    final user = client.auth.currentUser;

    if (user == null) {
      return 0;
    }

    final response = await client
        .from('notifications')
        .select('id')
        .eq('user_id', user.id)
        .eq('is_read', false);

    return response.length;
  }

  Future<void> markAsRead(String notificationId) async {
    await client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  Future<void> markAllAsRead() async {
    final user = client.auth.currentUser;

    if (user == null) return;

    await client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', user.id)
        .eq('is_read', false);
  }
}
