import 'package:equatable/equatable.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';

enum MessagingStatus { initial, loading, success, failure }

class MessagingState extends Equatable {
  final MessagingStatus conversationsStatus;
  final List<Conversation> conversations;
  final Conversation? selectedConversation;
  final MessagingStatus messagesStatus;
  final List<ChatMessage> messages;
  final bool isSending;
  final Conversation? startedConversation;
  final String? errorMessage;

  const MessagingState({
    this.conversationsStatus = MessagingStatus.initial,
    this.conversations = const [],
    this.selectedConversation,
    this.messagesStatus = MessagingStatus.initial,
    this.messages = const [],
    this.isSending = false,
    this.startedConversation,
    this.errorMessage,
  });

  /// Total unread conversations count
  int get unreadCount => conversations.where((c) => c.isUnread).length;

  MessagingState copyWith({
    MessagingStatus? conversationsStatus,
    List<Conversation>? conversations,
    Conversation? selectedConversation,
    bool clearSelectedConversation = false,
    MessagingStatus? messagesStatus,
    List<ChatMessage>? messages,
    bool? isSending,
    Conversation? startedConversation,
    bool clearStartedConversation = false,
    String? errorMessage,
  }) {
    return MessagingState(
      conversationsStatus: conversationsStatus ?? this.conversationsStatus,
      conversations: conversations ?? this.conversations,
      selectedConversation: clearSelectedConversation
          ? null
          : (selectedConversation ?? this.selectedConversation),
      messagesStatus: messagesStatus ?? this.messagesStatus,
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      startedConversation: clearStartedConversation
          ? null
          : (startedConversation ?? this.startedConversation),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    conversationsStatus,
    conversations,
    selectedConversation,
    messagesStatus,
    messages,
    isSending,
    startedConversation,
    errorMessage,
  ];
}
