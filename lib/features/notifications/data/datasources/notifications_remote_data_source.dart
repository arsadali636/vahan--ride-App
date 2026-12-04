import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/notifications_model.dart';

abstract class NotificationsRemoteDataSource {
  Future<NotificationListPageModel> getNotifications({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  });

  Future<int> getUnreadCount();

  Future<bool> markRead(String notificationId);

  Future<int> markAllRead();
}

class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  final ApiClient apiClient;

  NotificationsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<NotificationListPageModel> getNotifications({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, dynamic>{'page': page, 'page_size': pageSize};
    if (isRead != null) {
      queryParams['is_read'] = isRead;
    }

    final response = await apiClient.get(
      ApiEndpoints.notifications,
      queryParameters: queryParams,
    );
    final data = response is Response ? response.data : response;

    return NotificationListPageModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await apiClient.get(ApiEndpoints.notificationsUnreadCount);
    final data =
        (response is Response ? response.data : response)
            as Map<String, dynamic>;
    final count = data['unread_count'];
    if (count is int) return count;
    if (count is num) return count.toInt();
    if (count is String) return int.tryParse(count) ?? 0;
    return 0;
  }

  @override
  Future<bool> markRead(String notificationId) async {
    final endpoint = ApiEndpoints.notificationRead(notificationId);
    final response = await apiClient.patch(endpoint);
    final data =
        (response is Response ? response.data : response)
            as Map<String, dynamic>?;
    return data?['success'] == true;
  }

  @override
  Future<int> markAllRead() async {
    final response = await apiClient.post(
      ApiEndpoints.notificationsReadAll,
      data: const {},
    );
    final data =
        (response is Response ? response.data : response)
            as Map<String, dynamic>?;
    final marked = data?['marked_read'];
    if (marked is int) return marked;
    if (marked is num) return marked.toInt();
    return 0;
  }
}
