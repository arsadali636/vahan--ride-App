import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:doc_connect_app/features/notifications/data/models/notifications_model.dart';
import 'package:doc_connect_app/features/notifications/data/repositories/notifications_repository_impl.dart';

class _FakeRemoteDataSource implements NotificationsRemoteDataSource {
  NotificationListPageModel listPage = const NotificationListPageModel(
    total: 1,
    page: 1,
    pageSize: 20,
    unreadCount: 1,
    results: [
      AppNotificationModel(
        id: 'n1',
        type: 'JOB_ALERT',
        title: 'New Cardiologist Role',
        isRead: false,
      ),
    ],
  );
  int unreadCount = 1;
  bool markReadResult = true;
  int markAllReadResult = 1;

  @override
  Future<NotificationListPageModel> getNotifications({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  }) async {
    return listPage;
  }

  @override
  Future<int> getUnreadCount() async => unreadCount;

  @override
  Future<bool> markRead(String notificationId) async => markReadResult;

  @override
  Future<int> markAllRead() async => markAllReadResult;
}

void main() {
  late _FakeRemoteDataSource fakeRemote;
  late NotificationsRepositoryImpl repository;

  setUp(() {
    fakeRemote = _FakeRemoteDataSource();
    repository = NotificationsRepositoryImpl(remoteDataSource: fakeRemote);
  });

  group('NotificationsRepositoryImpl', () {
    test('getNotifications delegates to remote data source', () async {
      final res = await repository.getNotifications();
      expect(res.results.length, 1);
      expect(res.results.first.title, 'New Cardiologist Role');
    });

    test('getUnreadCount delegates to remote data source', () async {
      final count = await repository.getUnreadCount();
      expect(count, 1);
    });

    test('markRead delegates to remote data source', () async {
      final ok = await repository.markRead('n1');
      expect(ok, true);
    });

    test('markAllRead delegates to remote data source', () async {
      final count = await repository.markAllRead();
      expect(count, 1);
    });
  });
}
