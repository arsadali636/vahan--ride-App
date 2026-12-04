import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/messaging/domain/entities/chat_message.dart';
import 'package:doc_connect_app/features/messaging/domain/entities/conversation.dart';
import 'package:doc_connect_app/features/messaging/domain/repositories/messaging_repository.dart';
import 'package:doc_connect_app/features/messaging/presentation/bloc/messaging_bloc.dart';

class _MockMessagingRepository implements MessagingRepository {
  List<Conversation> conversations = [
    const Conversation(
      id: 'c1',
      participantName: 'Dr. Arjun Sharma',
      lastMessage: 'Consultation needed',
    ),
  ];

  List<ChatMessage> messages = [
    ChatMessage(
      id: 'm1',
      conversationId: 'c1',
      senderId: 'other-user',
      content: 'Consultation needed',
      createdAt: DateTime.now(),
    ),
  ];

  @override
  Future<List<Conversation>> getConversations() async => conversations;

  @override
  Future<Conversation> startConversation({
    required String participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
  }) async {
    return Conversation(
      id: 'c2',
      participantUserId: participantUserId,
      participantName: participantName ?? 'New Colleague',
    );
  }

  @override
  Future<List<ChatMessage>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async => messages;

  @override
  Future<ChatMessage> sendMessage(
    String conversationId,
    String content, {
    String messageType = 'TEXT',
  }) async {
    return ChatMessage(
      id: 'm-sent',
      conversationId: conversationId,
      senderId: 'me',
      content: content,
      createdAt: DateTime.now(),
    );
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

  @override
  void cacheParticipant({
    required String conversationId,
    String? participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
  }) {}
}

void main() {
  late _MockMessagingRepository repository;
  late MessagingBloc bloc;

  setUp(() {
    repository = _MockMessagingRepository();
    bloc = MessagingBloc(repository: repository);
  });

  tearDown(() {
    bloc.close();
  });

  group('MessagingBloc', () {
    test('initial state has empty conversations and initial status', () {
      expect(bloc.state.conversationsStatus, MessagingStatus.initial);
      expect(bloc.state.conversations, isEmpty);
    });

    test('ConversationsLoadRequested loads conversations list', () async {
      bloc.add(const ConversationsLoadRequested(refresh: true));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<MessagingState>(
            (s) => s.conversationsStatus == MessagingStatus.loading,
          ),
          predicate<MessagingState>(
            (s) =>
                s.conversationsStatus == MessagingStatus.success &&
                s.conversations.length == 1 &&
                s.conversations.first.id == 'c1',
          ),
        ]),
      );
    });

    test('ConversationStarted creates and appends conversation', () async {
      bloc.add(
        const ConversationStarted(
          participantUserId: 'u-123',
          participantName: 'Dr. Priya Mehta',
        ),
      );

      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<MessagingState>(
            (s) => s.conversationsStatus == MessagingStatus.loading,
          ),
          predicate<MessagingState>(
            (s) =>
                s.conversationsStatus == MessagingStatus.success &&
                s.startedConversation?.id == 'c2',
          ),
        ]),
      );
    });

    test(
      'MessageSent appends optimistic message and confirms with ID',
      () async {
        bloc.add(const MessagesLoadRequested('c1'));
        await Future.delayed(const Duration(milliseconds: 20));

        bloc.add(
          const MessageSent(conversationId: 'c1', content: 'Yes, available'),
        );

        await expectLater(
          bloc.stream,
          emitsInOrder([
            predicate<MessagingState>(
              (s) => s.messages.any(
                (m) => m.content == 'Yes, available' && m.isPending,
              ),
            ),
            predicate<MessagingState>(
              (s) => s.messages.any(
                (m) => m.content == 'Yes, available' && !m.isPending,
              ),
            ),
          ]),
        );
      },
    );
  });
}
