import 'package:equatable/equatable.dart';
import '../../domain/entities/conversation.dart';

abstract class MessagingEvent extends Equatable {
  const MessagingEvent();

  @override
  List<Object?> get props => [];
}

class ConversationsLoadRequested extends MessagingEvent {
  final bool refresh;

  const ConversationsLoadRequested({this.refresh = false});

  @override
  List<Object?> get props => [refresh];
}

class ConversationSelected extends MessagingEvent {
  final Conversation conversation;

  const ConversationSelected(this.conversation);

  @override
  List<Object?> get props => [conversation];
}

class MessagesLoadRequested extends MessagingEvent {
  final String conversationId;
  final int page;

  const MessagesLoadRequested(this.conversationId, {this.page = 1});

  @override
  List<Object?> get props => [conversationId, page];
}

class MessageSent extends MessagingEvent {
  final String conversationId;
  final String content;
  final String? senderId;

  const MessageSent({
    required this.conversationId,
    required this.content,
    this.senderId,
  });

  @override
  List<Object?> get props => [conversationId, content, senderId];
}

class ConversationStarted extends MessagingEvent {
  final String participantUserId;
  final String? participantDoctorId;
  final String? participantName;
  final String? participantHeadline;
  final String? participantAvatar;
  final String? participantPhone;

  const ConversationStarted({
    required this.participantUserId,
    this.participantDoctorId,
    this.participantName,
    this.participantHeadline,
    this.participantAvatar,
    this.participantPhone,
  });

  @override
  List<Object?> get props => [
    participantUserId,
    participantDoctorId,
    participantName,
    participantHeadline,
    participantAvatar,
    participantPhone,
  ];
}

class ConversationMarkReadRequested extends MessagingEvent {
  final String conversationId;

  const ConversationMarkReadRequested(this.conversationId);

  @override
  List<Object?> get props => [conversationId];
}

class ConversationBlockToggled extends MessagingEvent {
  final String conversationId;
  final bool block;

  const ConversationBlockToggled(this.conversationId, {required this.block});

  @override
  List<Object?> get props => [conversationId, block];
}

class ConversationReportRequested extends MessagingEvent {
  final String conversationId;
  final String reason;

  const ConversationReportRequested(
    this.conversationId, {
    this.reason = 'SPAM',
  });

  @override
  List<Object?> get props => [conversationId, reason];
}
