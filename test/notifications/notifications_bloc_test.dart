import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/notifications/domain/entities/app_notification.dart';
import 'package:doc_connect_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:doc_connect_app/features/notifications/presentation/bloc/notifications_bloc.dart';

class _MockNotificationsRepository implements NotificationsRepository {
  NotificationListPage listPage = const NotificationListPage(
    total: 2,
    page: 1,
    pageSize: 20,
    unreadCount: 1,
    results: [
      AppNotification(
        id: 'n1',
        type: 'CONNECTION_REQUEST',
        title: 'Connection request',
        body: 'Dr. Priya Mehta sent a request',
        isRead: false,
      ),
      AppNotification(
        id: 'n2',
        type: 'JOB_ALERT',
        title: 'Job alert',
        isRead: true,
      ),
    ],
  );

  bool failNext = false;

  @override
  Future<NotificationListPage> getNotifications({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (failNext) throw Exception('Network error');
    if (isRead == false) {
      return NotificationListPage(
        total: 1,
        page: 1,
        pageSize: 20,
        unreadCount: 1,
        results: listPage.results.where((n) => !n.isRead).toList(),
      );
    }
    return listPage;
  }

  @override
  Future<int> getUnreadCount() async => 1;

  @override
  Future<bool> markRead(String notificationId) async => true;

  @override
  Future<int> markAllRead() async => 1;
}

void main() {
  late _MockNotificationsRepository repository;
  late NotificationsBloc bloc;

  setUp(() {
    repository = _MockNotificationsRepository();
    bloc = NotificationsBloc(repository: repository);
  });

  tearDown(() {
    bloc.close();
  });

  group('NotificationsBloc', () {
    test('initial state has empty list and initial status', () {
      expect(bloc.state.status, NotificationsStatus.initial);
      expect(bloc.state.notifications, isEmpty);
      expect(bloc.state.unreadCount, 0);
    });

    test(
      'NotificationsLoadRequested loads notifications successfully',
      () async {
        bloc.add(const NotificationsLoadRequested(refresh: true));

        await expectLater(
          bloc.stream,
          emitsInOrder([
            predicate<NotificationsState>(
              (s) => s.status == NotificationsStatus.loading,
            ),
            predicate<NotificationsState>(
              (s) =>
                  s.status == NotificationsStatus.success &&
                  s.notifications.length == 2 &&
                  s.unreadCount == 1,
            ),
          ]),
        );
      },
    );

    test(
      'NotificationMarkReadRequested updates item isRead and decrements count',
      () async {
        bloc.add(const NotificationsLoadRequested(refresh: true));
        await Future.delayed(const Duration(milliseconds: 20));

        bloc.add(const NotificationMarkReadRequested('n1'));

        await expectLater(
          bloc.stream,
          emits(
            predicate<NotificationsState>(
              (s) =>
                  s.notifications.firstWhere((n) => n.id == 'n1').isRead ==
                      true &&
                  s.unreadCount == 0,
            ),
          ),
        );
      },
    );

    test(
      'MarkAllNotificationsReadRequested marks all items read and resets count',
      () async {
        bloc.add(const NotificationsLoadRequested(refresh: true));
        await Future.delayed(const Duration(milliseconds: 20));

        bloc.add(const MarkAllNotificationsReadRequested());

        await expectLater(
          bloc.stream,
          emits(
            predicate<NotificationsState>(
              (s) =>
                  s.notifications.every((n) => n.isRead == true) &&
                  s.unreadCount == 0,
            ),
          ),
        );
      },
    );
  });
}
