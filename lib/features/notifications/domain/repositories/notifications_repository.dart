import '../entities/app_notification.dart';

abstract class NotificationsRepository {
  Future<NotificationListPage> getNotifications({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  });

  Future<int> getUnreadCount();

  Future<bool> markRead(String notificationId);

  Future<int> markAllRead();
}
