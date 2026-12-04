import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/messaging/data/datasources/messaging_remote_data_source.dart';
import 'package:doc_connect_app/features/messaging/data/models/messaging_model.dart';
import 'package:doc_connect_app/features/messaging/data/repositories/messaging_repository_impl.dart';

class _FakeRemoteDataSource implements MessagingRemoteDataSource {
  List<ConversationModel> conversations = [
    const ConversationModel(id: 'conv-1', lastMessage: 'Good evening'),
  ];

  @override
  Future<List<ConversationModel>> getConversations() async => conversations;

  @override
  Future<ConversationCreateOutModel> startConversation(
    String participantUserId,
  ) async {
    return const ConversationCreateOutModel(
      conversationId: 'conv-1',
      existing: true,
    );
  }

  @override
  Future<MessagesResponseModel> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    return MessagesResponseModel(
      total: 1,
      page: 1,
      messages: [
        ChatMessageModel(
          id: 'msg-1',
          conversationId: conversationId,
          senderId: 'user-other',
          content: 'Good evening',
          createdAt: DateTime.now(),
        ),
      ],
    );
  }

  @override
  Future<SendMessageOutModel> sendMessage(
    String conversationId,
    String content, {
    String messageType = 'TEXT',
  }) async {
    return SendMessageOutModel(id: 'msg-2', createdAt: DateTime.now());
  }

  @override
  Future<bool> markAsRead(String conversationId) async => true;

  @override
  Future<bool> blockConversation(String conversationId) async => true;

  @override
  Future<bool> unblockConversation(String conversationId) async => true;

  @override
  Future<bool> reportConversation(
    String conversationId, {
    String reason = 'SPAM',
  }) async => true;
}

void main() {
  late _FakeRemoteDataSource fakeRemote;
  late MessagingRepositoryImpl repository;

  setUp(() {
    fakeRemote = _FakeRemoteDataSource();
    repository = MessagingRepositoryImpl(remoteDataSource: fakeRemote);
  });

  group('MessagingRepositoryImpl', () {
    test(
      'startConversation registers participant in cache and returns Conversation',
      () async {
        final conv = await repository.startConversation(
          participantUserId: 'user-456',
          participantName: 'Dr. Priya Mehta',
          participantHeadline: 'Pediatric Specialist',
        );

        expect(conv.id, 'conv-1');
        expect(conv.participantName, 'Dr. Priya Mehta');

        // Subsequent getConversations populates cached participant info!
        final list = await repository.getConversations();
        expect(list.first.participantName, 'Dr. Priya Mehta');
      },
    );

    test('getMessages delegates to remote data source', () async {
      final messages = await repository.getMessages('conv-1');
      expect(messages.length, 1);
      expect(messages.first.content, 'Good evening');
    });

    test('sendMessage delegates to remote data source', () async {
      final message = await repository.sendMessage('conv-1', 'Hello there');
      expect(message.id, 'msg-2');
      expect(message.content, 'Hello there');
    });
  });
}
