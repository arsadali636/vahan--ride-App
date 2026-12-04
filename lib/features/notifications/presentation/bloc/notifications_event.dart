import 'package:equatable/equatable.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class NotificationsLoadRequested extends NotificationsEvent {
  final bool? isReadFilter;
  final bool refresh;

  const NotificationsLoadRequested({this.isReadFilter, this.refresh = false});

  @override
  List<Object?> get props => [isReadFilter, refresh];
}

class NotificationMarkReadRequested extends NotificationsEvent {
  final String notificationId;

  const NotificationMarkReadRequested(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsReadRequested extends NotificationsEvent {
  const MarkAllNotificationsReadRequested();
}

class NotificationsUnreadCountRequested extends NotificationsEvent {
  const NotificationsUnreadCountRequested();
}
