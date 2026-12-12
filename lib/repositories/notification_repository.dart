import '../core/services/notification_service.dart';

class NotificationRepository {
  final NotificationService _service = NotificationService();

  Future<List<Map<String, dynamic>>> getNotifications() {
    return _service.getNotifications();
  }

  Future<int> getUnreadCount() {
    return _service.getUnreadCount();
  }

  Future<void> markAsRead(String notificationId) {
    return _service.markAsRead(notificationId);
  }

  Future<void> markAllAsRead() {
    return _service.markAllAsRead();
  }
}
