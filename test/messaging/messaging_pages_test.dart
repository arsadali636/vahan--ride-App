import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/app/dependency_injection.dart';
import 'package:doc_connect_app/core/models/user_model.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:doc_connect_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:doc_connect_app/features/messaging/domain/entities/chat_message.dart';
import 'package:doc_connect_app/features/messaging/domain/entities/conversation.dart';
import 'package:doc_connect_app/features/messaging/domain/repositories/messaging_repository.dart';
import 'package:doc_connect_app/features/messaging/presentation/bloc/messaging_bloc.dart';
import 'package:doc_connect_app/features/messaging/presentation/pages/chat_page.dart';
import 'package:doc_connect_app/features/messaging/presentation/pages/messaging_page.dart';

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc()
    : super(
        const AuthAuthenticated(
          user: UserModel(
            id: 'me-user',
            firstName: 'Arjun',
            lastName: 'Sharma',
          ),
        ),
      );

  @override
  void handleSessionExpired() {}

  @override
  Future<void> signOut() async {}
}

class _TestMessagingBloc extends MessagingBloc {
  _TestMessagingBloc({required super.repository});

  void emitState(MessagingState state) => emit(state);
}

class _MockMessagingRepository implements MessagingRepository {
  @override
  Future<List<Conversation>> getConversations() async => [];

  @override
  Future<Conversation> startConversation({
    required String participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
  }) async => const Conversation(id: 'conv-new');

  @override
  Future<List<ChatMessage>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async => [];

  @override
  Future<ChatMessage> sendMessage(
    String conversationId,
    String content, {
    String messageType = 'TEXT',
  }) async {
    return ChatMessage(
      id: 'msg-sent-1',
      conversationId: conversationId,
      senderId: 'me-user',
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
  late _FakeAuthBloc authBloc;
  late _TestMessagingBloc messagingBloc;

  setUp(() {
    final getIt = DependencyInjection.instance;
    if (getIt.isRegistered<MessagingRepository>()) {
      getIt.unregister<MessagingRepository>();
    }
    if (getIt.isRegistered<MessagingBloc>()) {
      getIt.unregister<MessagingBloc>();
    }
    if (getIt.isRegistered<AuthBloc>()) {
      getIt.unregister<AuthBloc>();
    }

    final repo = _MockMessagingRepository();
    getIt.registerLazySingleton<MessagingRepository>(() => repo);

    authBloc = _FakeAuthBloc();
    getIt.registerSingleton<AuthBloc>(authBloc);

    messagingBloc = _TestMessagingBloc(repository: repo);
    getIt.registerFactory<MessagingBloc>(() => messagingBloc);
  });

  tearDown(() {
    authBloc.close();
    messagingBloc.close();
  });

  testWidgets(
    'MessagingPage renders conversations list with participant name and snippet',
    (WidgetTester tester) async {
      messagingBloc.emitState(
        MessagingState(
          conversationsStatus: MessagingStatus.success,
          conversations: [
            Conversation(
              id: 'conv-test-1',
              participantName: 'Dr. Pavan Dubey',
              participantHeadline: 'Consultant Neurologist',
              lastMessage: 'Let us coordinate the shift tomorrow.',
              lastMessageAt: DateTime.now(),
              lastReadAt: null,
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<MessagingBloc>.value(value: messagingBloc),
          ],
          child: const MaterialApp(home: MessagingPage()),
        ),
      );

      await tester.pump();

      expect(find.text('Messaging'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Dr. Pavan Dubey'), findsOneWidget);
      expect(
        find.text('Let us coordinate the shift tomorrow.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('ChatPage renders header buttons and message bubbles', (
    WidgetTester tester,
  ) async {
    const conv = Conversation(
      id: 'conv-test-1',
      participantName: 'Dr. Pavan Dubey',
      participantHeadline: 'Consultant Neurologist',
      participantPhone: '9876543210',
    );

    messagingBloc.emitState(
      MessagingState(
        messagesStatus: MessagingStatus.success,
        messages: [
          ChatMessage(
            id: 'msg-1',
            conversationId: 'conv-test-1',
            senderId: 'other-user',
            content: 'Hello Dr. Arjun!',
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<MessagingBloc>.value(value: messagingBloc),
        ],
        child: const MaterialApp(home: ChatPage(conversation: conv)),
      ),
    );

    await tester.pump();

    expect(find.text('Dr. Pavan Dubey'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Hello Dr. Arjun!'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
