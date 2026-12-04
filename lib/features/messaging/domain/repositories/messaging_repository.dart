import '../entities/chat_message.dart';
import '../entities/conversation.dart';

abstract class MessagingRepository {
  Future<List<Conversation>> getConversations();

  Future<Conversation> startConversation({
    required String participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
  });

  Future<List<ChatMessage>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  });

  Future<ChatMessage> sendMessage(
    String conversationId,
    String content, {
    String messageType = 'TEXT',
  });

  Future<bool> markAsRead(String conversationId);

  Future<bool> blockConversation(String conversationId);

  Future<bool> unblockConversation(String conversationId);

  Future<bool> reportConversation(
    String conversationId, {
    String reason = 'SPAM',
  });

  void cacheParticipant({
    required String conversationId,
    String? participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
  });
}
