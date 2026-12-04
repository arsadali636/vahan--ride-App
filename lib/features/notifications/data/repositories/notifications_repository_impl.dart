import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource remoteDataSource;

  NotificationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<NotificationListPage> getNotifications({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  }) {
    return remoteDataSource.getNotifications(
      isRead: isRead,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<int> getUnreadCount() {
    return remoteDataSource.getUnreadCount();
  }

  @override
  Future<bool> markRead(String notificationId) {
    return remoteDataSource.markRead(notificationId);
  }

  @override
  Future<int> markAllRead() {
    return remoteDataSource.markAllRead();
  }
}
