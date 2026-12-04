import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/app/dependency_injection.dart';
import 'package:doc_connect_app/features/notifications/domain/entities/app_notification.dart';
import 'package:doc_connect_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:doc_connect_app/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:doc_connect_app/features/notifications/presentation/pages/notifications_page.dart';

class _MockRepo implements NotificationsRepository {
  @override
  Future<NotificationListPage> getNotifications({
    bool? isRead,
    int page = 1,
    int pageSize = 20,
  }) async {
    return const NotificationListPage(
      total: 1,
      page: 1,
      pageSize: 20,
      unreadCount: 1,
      results: [
        AppNotification(
          id: 'notif-1',
          type: 'CONNECTION_REQUEST',
          title: 'Dr. Priya Mehta',
          body: 'Wants to connect with you.',
          isRead: false,
        ),
      ],
    );
  }

  @override
  Future<int> getUnreadCount() async => 1;

  @override
  Future<bool> markRead(String notificationId) async => true;

  @override
  Future<int> markAllRead() async => 1;
}

void main() {
  setUp(() {
    final getIt = DependencyInjection.instance;
    if (getIt.isRegistered<NotificationsRepository>()) {
      getIt.unregister<NotificationsRepository>();
    }
    if (getIt.isRegistered<NotificationsBloc>()) {
      getIt.unregister<NotificationsBloc>();
    }

    final repo = _MockRepo();
    getIt.registerLazySingleton<NotificationsRepository>(() => repo);
    getIt.registerFactory<NotificationsBloc>(
      () => NotificationsBloc(repository: repo),
    );
  });

  testWidgets('NotificationsPage renders header and notification tile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotificationsPage()));

    // Initial pump and wait for loading to complete
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Dr. Priya Mehta'), findsOneWidget);
    expect(find.text('Wants to connect with you.'), findsOneWidget);
  });
}
