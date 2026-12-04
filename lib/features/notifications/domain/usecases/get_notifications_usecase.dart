import '../entities/app_notification.dart';
import '../repositories/notifications_repository.dart';

class GetNotificationsUseCase {
  final NotificationsRepository repository;

  GetNotificationsUseCase(this.repository);

  Future<NotificationListPage> call({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  }) {
    return repository.getNotifications(
      isRead: isRead,
      page: page,
      pageSize: pageSize,
    );
  }
}
