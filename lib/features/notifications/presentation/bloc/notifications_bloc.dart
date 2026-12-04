import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/notifications_repository.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

export 'notifications_event.dart';
export 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository repository;

  NotificationsBloc({required this.repository})
    : super(const NotificationsState()) {
    on<NotificationsLoadRequested>(_onLoadRequested);
    on<NotificationMarkReadRequested>(_onMarkReadRequested);
    on<MarkAllNotificationsReadRequested>(_onMarkAllReadRequested);
    on<NotificationsUnreadCountRequested>(_onUnreadCountRequested);
  }

  Future<void> _onLoadRequested(
    NotificationsLoadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final isRefresh =
        event.refresh || state.status == NotificationsStatus.initial;
    final targetPage = isRefresh ? 1 : state.currentPage + 1;

    if (!isRefresh && state.hasReachedMax) return;

    if (isRefresh) {
      emit(
        state.copyWith(
          status: NotificationsStatus.loading,
          isReadFilter: event.isReadFilter,
          clearIsReadFilter: event.isReadFilter == null,
        ),
      );
    }

    try {
      final pageResult = await repository.getNotifications(
        isRead:
            event.isReadFilter ??
            (isRefresh ? event.isReadFilter : state.isReadFilter),
        page: targetPage,
        pageSize: 20,
      );

      final updatedList = isRefresh
          ? pageResult.results
          : [...state.notifications, ...pageResult.results];

      emit(
        state.copyWith(
          status: NotificationsStatus.success,
          notifications: updatedList,
          unreadCount: pageResult.unreadCount,
          currentPage: pageResult.page,
          hasReachedMax: updatedList.length >= pageResult.total,
          isReadFilter: event.isReadFilter,
          clearIsReadFilter: event.isReadFilter == null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onMarkReadRequested(
    NotificationMarkReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    // Optimistically mark as read in local list
    final updatedNotifications = state.notifications.map((n) {
      if (n.id == event.notificationId) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();

    final newUnreadCount = (state.unreadCount - 1).clamp(0, 99999);
    emit(
      state.copyWith(
        notifications: updatedNotifications,
        unreadCount: newUnreadCount,
      ),
    );

    try {
      await repository.markRead(event.notificationId);
    } catch (_) {
      // Revert if needed, but in production non-critical markRead silent retry is standard
    }
  }

  Future<void> _onMarkAllReadRequested(
    MarkAllNotificationsReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    final updatedNotifications = state.notifications.map((n) {
      return n.copyWith(isRead: true);
    }).toList();

    emit(state.copyWith(notifications: updatedNotifications, unreadCount: 0));

    try {
      await repository.markAllRead();
    } catch (_) {}
  }

  Future<void> _onUnreadCountRequested(
    NotificationsUnreadCountRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      final count = await repository.getUnreadCount();
      emit(state.copyWith(unreadCount: count));
    } catch (_) {}
  }
}
