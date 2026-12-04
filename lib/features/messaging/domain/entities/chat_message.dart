import 'package:equatable/equatable.dart';

/// Domain entity representing a single message within a conversation.
class ChatMessage extends Equatable {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final String messageType;
  final String? fileId;
  final DateTime createdAt;
  final bool isPending;
  final bool isFailed;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    this.messageType = 'TEXT',
    this.fileId,
    required this.createdAt,
    this.isPending = false,
    this.isFailed = false,
  });

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? content,
    String? messageType,
    String? fileId,
    DateTime? createdAt,
    bool? isPending,
    bool? isFailed,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      messageType: messageType ?? this.messageType,
      fileId: fileId ?? this.fileId,
      createdAt: createdAt ?? this.createdAt,
      isPending: isPending ?? this.isPending,
      isFailed: isFailed ?? this.isFailed,
    );
  }

  @override
  List<Object?> get props => [
    id,
    conversationId,
    senderId,
    content,
    messageType,
    fileId,
    createdAt,
    isPending,
    isFailed,
  ];
}
