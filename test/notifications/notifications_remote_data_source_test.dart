import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/core/api/api_client.dart';
import 'package:doc_connect_app/core/constants/api_endpoints.dart';
import 'package:doc_connect_app/features/notifications/data/datasources/notifications_remote_data_source.dart';

class _MockApiClient extends ApiClient {
  _MockApiClient() : super(Dio(BaseOptions(baseUrl: 'http://test')));

  dynamic cannedData;
  String? lastPath;
  dynamic lastData;
  Map<String, dynamic>? lastQueryParams;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPath = path;
    lastQueryParams = queryParameters;
    return cannedData;
  }

  @override
  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPath = path;
    lastData = data;
    lastQueryParams = queryParameters;
    return cannedData;
  }

  @override
  Future<dynamic> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPath = path;
    lastData = data;
    lastQueryParams = queryParameters;
    return cannedData;
  }
}

void main() {
  late _MockApiClient apiClient;
  late NotificationsRemoteDataSourceImpl dataSource;

  setUp(() {
    apiClient = _MockApiClient();
    dataSource = NotificationsRemoteDataSourceImpl(apiClient: apiClient);
  });

  group('NotificationsRemoteDataSource', () {
    test('getNotifications parses paginated response correctly', () async {
      apiClient.cannedData = {
        'total': 1,
        'page': 1,
        'page_size': 20,
        'unread_count': 1,
        'results': [
          {
            'id': 'notif-1',
            'type': 'CONNECTION_REQUEST',
            'title': 'New connection',
            'body': 'Dr. Priya wants to connect',
            'is_read': false,
            'created_at': '2026-10-12T11:33:16.808Z',
          },
        ],
      };

      final result = await dataSource.getNotifications(isRead: false, page: 1);

      expect(apiClient.lastPath, ApiEndpoints.notifications);
      expect(apiClient.lastQueryParams?['is_read'], false);
      expect(result.total, 1);
      expect(result.unreadCount, 1);
      expect(result.results.length, 1);
      expect(result.results.first.id, 'notif-1');
      expect(result.results.first.type, 'CONNECTION_REQUEST');
      expect(result.results.first.isRead, false);
    });

    test('getUnreadCount returns integer count', () async {
      apiClient.cannedData = {'unread_count': 5};

      final count = await dataSource.getUnreadCount();

      expect(apiClient.lastPath, ApiEndpoints.notificationsUnreadCount);
      expect(count, 5);
    });

    test('markRead issues PATCH to endpoint and returns true', () async {
      apiClient.cannedData = {
        'success': true,
        'notification_id': 'notif-1',
        'is_read': true,
      };

      final ok = await dataSource.markRead('notif-1');

      expect(apiClient.lastPath, ApiEndpoints.notificationRead('notif-1'));
      expect(ok, true);
    });

    test(
      'markAllRead issues POST to read-all endpoint and returns count',
      () async {
        apiClient.cannedData = {'success': true, 'marked_read': 3};

        final count = await dataSource.markAllRead();

        expect(apiClient.lastPath, ApiEndpoints.notificationsReadAll);
        expect(count, 3);
      },
    );
  });
}
