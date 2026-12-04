import 'package:equatable/equatable.dart';

/// Domain entity representing a system notification in DocConnect Pro.
class AppNotification extends Equatable {
  final String id;
  final String type;
  final String title;
  final String? body;
  final Map<String, dynamic>? data;
  final String? deepLink;
  final bool isRead;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    this.body,
    this.data,
    this.deepLink,
    required this.isRead,
    this.createdAt,
  });

  AppNotification copyWith({
    String? id,
    String? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    String? deepLink,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      deepLink: deepLink ?? this.deepLink,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    data,
    deepLink,
    isRead,
    createdAt,
  ];
}

/// Paginated list of notifications with unread count.
class NotificationListPage extends Equatable {
  final int total;
  final int page;
  final int pageSize;
  final int unreadCount;
  final List<AppNotification> results;

  const NotificationListPage({
    required this.total,
    required this.page,
    required this.pageSize,
    required this.unreadCount,
    required this.results,
  });

  @override
  List<Object?> get props => [total, page, pageSize, unreadCount, results];
}
