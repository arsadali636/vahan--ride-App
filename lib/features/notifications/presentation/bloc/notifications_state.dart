import 'package:equatable/equatable.dart';
import '../../domain/entities/app_notification.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final int unreadCount;
  final bool? isReadFilter;
  final bool hasReachedMax;
  final int currentPage;
  final String? errorMessage;

  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.notifications = const [],
    this.unreadCount = 0,
    this.isReadFilter,
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.errorMessage,
  });

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? notifications,
    int? unreadCount,
    bool? isReadFilter,
    bool? clearIsReadFilter,
    bool? hasReachedMax,
    int? currentPage,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isReadFilter: clearIsReadFilter == true
          ? null
          : (isReadFilter ?? this.isReadFilter),
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    notifications,
    unreadCount,
    isReadFilter,
    hasReachedMax,
    currentPage,
    errorMessage,
  ];
}
