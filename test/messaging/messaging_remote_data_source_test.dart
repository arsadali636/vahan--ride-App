import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/core/api/api_client.dart';
import 'package:doc_connect_app/core/constants/api_endpoints.dart';
import 'package:doc_connect_app/features/messaging/data/datasources/messaging_remote_data_source.dart';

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
  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool requiresAuth = true,
  }) async {
    lastPath = path;
    return cannedData;
  }
}

void main() {
  late _MockApiClient apiClient;
  late MessagingRemoteDataSourceImpl dataSource;

  setUp(() {
    apiClient = _MockApiClient();
    dataSource = MessagingRemoteDataSourceImpl(apiClient: apiClient);
  });

  group('MessagingRemoteDataSource', () {
    test('getConversations parses conversations list', () async {
      apiClient.cannedData = [
        {
          'conversation_id': 'conv-123',
          'type': 'DIRECT',
          'last_message': 'Hello Doctor',
          'last_message_at': '2026-11-03T16:25:34.580Z',
          'last_read_at': null,
        },
      ];

      final result = await dataSource.getConversations();

      expect(apiClient.lastPath, ApiEndpoints.messagingConversations);
      expect(result.length, 1);
      expect(result.first.id, 'conv-123');
      expect(result.first.lastMessage, 'Hello Doctor');
      expect(result.first.isUnread, true);
    });

    test(
      'startConversation issues POST and returns ConversationCreateOutModel',
      () async {
        apiClient.cannedData = {
          'conversation_id': 'conv-456',
          'existing': false,
        };

        final res = await dataSource.startConversation('user-789');

        expect(apiClient.lastPath, ApiEndpoints.messagingConversations);
        expect((apiClient.lastData as Map)['participant_user_id'], 'user-789');
        expect(res.conversationId, 'conv-456');
        expect(res.existing, false);
      },
    );

    test('getMessages parses messages response', () async {
      apiClient.cannedData = {
        'total': 1,
        'page': 1,
        'messages': [
          {
            'id': 'msg-1',
            'sender_id': 'sender-1',
            'content': 'How is the patient?',
            'message_type': 'TEXT',
            'created_at': '2026-11-03T16:25:34.580Z',
          },
        ],
      };

      final res = await dataSource.getMessages('conv-123');

      expect(
        apiClient.lastPath,
        ApiEndpoints.messagingConversationMessages('conv-123'),
      );
      expect(res.messages.length, 1);
      expect(res.messages.first.content, 'How is the patient?');
    });

    test('sendMessage issues POST and returns SendMessageOutModel', () async {
      apiClient.cannedData = {
        'id': 'msg-new',
        'created_at': '2026-11-03T16:25:34.580Z',
      };

      final res = await dataSource.sendMessage('conv-123', 'Stable now');

      expect(
        apiClient.lastPath,
        ApiEndpoints.messagingConversationMessages('conv-123'),
      );
      expect((apiClient.lastData as Map)['content'], 'Stable now');
      expect(res.id, 'msg-new');
    });

    test('markAsRead issues POST to read endpoint', () async {
      apiClient.cannedData = {'success': true};

      final ok = await dataSource.markAsRead('conv-123');

      expect(
        apiClient.lastPath,
        ApiEndpoints.messagingConversationRead('conv-123'),
      );
      expect(ok, true);
    });

    test(
      'blockConversation and unblockConversation work as expected',
      () async {
        final blockOk = await dataSource.blockConversation('conv-123');
        expect(blockOk, true);

        final unblockOk = await dataSource.unblockConversation('conv-123');
        expect(unblockOk, true);
      },
    );

    test('reportConversation issues POST with reason query param', () async {
      final ok = await dataSource.reportConversation(
        'conv-123',
        reason: 'SPAM',
      );

      expect(
        apiClient.lastPath,
        ApiEndpoints.messagingConversationReport('conv-123'),
      );
      expect(apiClient.lastQueryParams?['reason'], 'SPAM');
      expect(ok, true);
    });
  });
}
