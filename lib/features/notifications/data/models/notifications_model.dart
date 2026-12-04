import '../../domain/entities/app_notification.dart';

/// Data transfer object for a single notification from `/api/v1/notifications/`.
class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.type,
    required super.title,
    super.body,
    super.data,
    super.deepLink,
    required super.isRead,
    super.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    if (json['created_at'] != null) {
      try {
        parsedDate = DateTime.parse(json['created_at'].toString()).toLocal();
      } catch (_) {
        parsedDate = null;
      }
    }

    return AppNotificationModel(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'SYSTEM',
      title: json['title']?.toString() ?? 'Notification',
      body: json['body']?.toString(),
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : null,
      deepLink: json['deep_link']?.toString(),
      isRead: json['is_read'] == true,
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      if (body != null) 'body': body,
      if (data != null) 'data': data,
      if (deepLink != null) 'deep_link': deepLink,
      'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
    };
  }
}

/// Data transfer object for `NotificationListResponse`.
class NotificationListPageModel extends NotificationListPage {
  const NotificationListPageModel({
    required super.total,
    required super.page,
    required super.pageSize,
    required super.unreadCount,
    required super.results,
  });

  factory NotificationListPageModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List<dynamic>? ?? [];
    final results = rawResults
        .whereType<Map<String, dynamic>>()
        .map(AppNotificationModel.fromJson)
        .toList();

    return NotificationListPageModel(
      total: _parseInt(json['total']),
      page: _parseInt(json['page'], defaultValue: 1),
      pageSize: _parseInt(json['page_size'], defaultValue: 20),
      unreadCount: _parseInt(json['unread_count']),
      results: results,
    );
  }

  static int _parseInt(dynamic val, {int defaultValue = 0}) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? defaultValue;
    return defaultValue;
  }
}
