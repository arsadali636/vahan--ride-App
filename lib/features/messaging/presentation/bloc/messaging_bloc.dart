import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/messaging_repository.dart';
import 'messaging_event.dart';
import 'messaging_state.dart';

export 'messaging_event.dart';
export 'messaging_state.dart';

class MessagingBloc extends Bloc<MessagingEvent, MessagingState> {
  final MessagingRepository repository;

  MessagingBloc({required this.repository}) : super(const MessagingState()) {
    on<ConversationsLoadRequested>(_onConversationsLoadRequested);
    on<ConversationSelected>(_onConversationSelected);
    on<MessagesLoadRequested>(_onMessagesLoadRequested);
    on<MessageSent>(_onMessageSent);
    on<ConversationStarted>(_onConversationStarted);
    on<ConversationMarkReadRequested>(_onConversationMarkReadRequested);
    on<ConversationBlockToggled>(_onConversationBlockToggled);
    on<ConversationReportRequested>(_onConversationReportRequested);
  }

  Future<void> _onConversationsLoadRequested(
    ConversationsLoadRequested event,
    Emitter<MessagingState> emit,
  ) async {
    final isRefresh =
        event.refresh || state.conversationsStatus == MessagingStatus.initial;
    if (isRefresh) {
      emit(state.copyWith(conversationsStatus: MessagingStatus.loading));
    }
    try {
      final list = await repository.getConversations();
      emit(
        state.copyWith(
          conversationsStatus: MessagingStatus.success,
          conversations: list,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          conversationsStatus: MessagingStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onConversationSelected(
    ConversationSelected event,
    Emitter<MessagingState> emit,
  ) {
    emit(
      state.copyWith(
        selectedConversation: event.conversation,
        messages: const [],
        messagesStatus: MessagingStatus.loading,
      ),
    );
    add(MessagesLoadRequested(event.conversation.id));
    add(ConversationMarkReadRequested(event.conversation.id));
  }

  Future<void> _onMessagesLoadRequested(
    MessagesLoadRequested event,
    Emitter<MessagingState> emit,
  ) async {
    emit(state.copyWith(messagesStatus: MessagingStatus.loading));
    try {
      final list = await repository.getMessages(
        event.conversationId,
        page: event.page,
      );
      // Sort messages chronologically (oldest at top, newest at bottom)
      final sorted = List<ChatMessage>.from(list)
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      emit(
        state.copyWith(
          messagesStatus: MessagingStatus.success,
          messages: sorted,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          messagesStatus: MessagingStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onMessageSent(
    MessageSent event,
    Emitter<MessagingState> emit,
  ) async {
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final optimisticMessage = ChatMessage(
      id: tempId,
      conversationId: event.conversationId,
      senderId: event.senderId ?? 'me',
      content: event.content,
      createdAt: DateTime.now(),
      isPending: true,
    );

    // Optimistically append the sent message
    final currentList = List<ChatMessage>.from(state.messages)
      ..add(optimisticMessage);
    emit(state.copyWith(messages: currentList, isSending: true));

    // Also update last message in conversation list
    final updatedConversations = state.conversations.map((c) {
      if (c.id == event.conversationId) {
        return c.copyWith(
          lastMessage: event.content,
          lastMessageAt: DateTime.now(),
          lastReadAt: DateTime.now(),
        );
      }
      return c;
    }).toList();
    emit(state.copyWith(conversations: updatedConversations));

    try {
      final sent = await repository.sendMessage(
        event.conversationId,
        event.content,
      );
      final finalizedMessages = state.messages.map((m) {
        if (m.id == tempId) {
          return m.copyWith(id: sent.id, isPending: false);
        }
        return m;
      }).toList();
      emit(state.copyWith(messages: finalizedMessages, isSending: false));
    } catch (e) {
      final failedMessages = state.messages.map((m) {
        if (m.id == tempId) {
          return m.copyWith(isPending: false, isFailed: true);
        }
        return m;
      }).toList();
      emit(
        state.copyWith(
          messages: failedMessages,
          isSending: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onConversationStarted(
    ConversationStarted event,
    Emitter<MessagingState> emit,
  ) async {
    emit(state.copyWith(conversationsStatus: MessagingStatus.loading));
    try {
      final conversation = await repository.startConversation(
        participantUserId: event.participantUserId,
        participantDoctorId: event.participantDoctorId,
        participantName: event.participantName,
        participantHeadline: event.participantHeadline,
        participantAvatar: event.participantAvatar,
        participantPhone: event.participantPhone,
      );

      // Add to conversations list if not present
      final exists = state.conversations.any((c) => c.id == conversation.id);
      final updatedList = exists
          ? state.conversations
                .map((c) => c.id == conversation.id ? conversation : c)
                .toList()
          : [conversation, ...state.conversations];

      emit(
        state.copyWith(
          conversationsStatus: MessagingStatus.success,
          conversations: updatedList,
          selectedConversation: conversation,
          startedConversation: conversation,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          conversationsStatus: MessagingStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onConversationMarkReadRequested(
    ConversationMarkReadRequested event,
    Emitter<MessagingState> emit,
  ) async {
    final updatedList = state.conversations.map((c) {
      if (c.id == event.conversationId) {
        return c.copyWith(lastReadAt: DateTime.now());
      }
      return c;
    }).toList();

    emit(state.copyWith(conversations: updatedList));

    try {
      await repository.markAsRead(event.conversationId);
    } catch (_) {}
  }

  Future<void> _onConversationBlockToggled(
    ConversationBlockToggled event,
    Emitter<MessagingState> emit,
  ) async {
    try {
      if (event.block) {
        await repository.blockConversation(event.conversationId);
      } else {
        await repository.unblockConversation(event.conversationId);
      }
      final updatedList = state.conversations.map((c) {
        if (c.id == event.conversationId) {
          return c.copyWith(isBlocked: event.block);
        }
        return c;
      }).toList();
      emit(state.copyWith(conversations: updatedList));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onConversationReportRequested(
    ConversationReportRequested event,
    Emitter<MessagingState> emit,
  ) async {
    try {
      await repository.reportConversation(
        event.conversationId,
        reason: event.reason,
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }
}
