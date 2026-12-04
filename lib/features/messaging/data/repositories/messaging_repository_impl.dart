import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/messaging_repository.dart';
import '../datasources/messaging_remote_data_source.dart';

class _CachedParticipant {
  final String? userId;
  final String? doctorId;
  final String? name;
  final String? headline;
  final String? avatar;
  final String? phone;

  const _CachedParticipant({
    this.userId,
    this.doctorId,
    this.name,
    this.headline,
    this.avatar,
    this.phone,
  });
}

class MessagingRepositoryImpl implements MessagingRepository {
  final MessagingRemoteDataSource remoteDataSource;

  // In-memory cache for participant profiles mapped by conversationId & userId
  final Map<String, _CachedParticipant> _convParticipantCache = {};
  final Map<String, _CachedParticipant> _userParticipantCache = {};

  MessagingRepositoryImpl({required this.remoteDataSource});

  @override
  void cacheParticipant({
    required String conversationId,
    String? participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
  }) {
    final entry = _CachedParticipant(
      userId: participantUserId,
      doctorId: participantDoctorId,
      name: participantName,
      headline: participantHeadline,
      avatar: participantAvatar,
      phone: participantPhone,
    );
    _convParticipantCache[conversationId] = entry;
    if (participantUserId != null) {
      _userParticipantCache[participantUserId] = entry;
    }
  }

  @override
  Future<List<Conversation>> getConversations() async {
    final models = await remoteDataSource.getConversations();
    return models.map((conv) {
      if (conv.participantName != null && conv.participantName!.isNotEmpty) {
        cacheParticipant(
          conversationId: conv.id,
          participantUserId: conv.participantUserId,
          participantDoctorId: conv.participantDoctorId,
          participantName: conv.participantName,
          participantHeadline: conv.participantHeadline,
          participantAvatar: conv.participantAvatar,
          participantPhone: conv.participantPhone,
        );
      }
      final cached =
          _convParticipantCache[conv.id] ??
          (conv.participantUserId != null
              ? _userParticipantCache[conv.participantUserId]
              : null);

      if (cached != null) {
        return conv.copyWith(
          participantUserId: cached.userId ?? conv.participantUserId,
          participantDoctorId: cached.doctorId ?? conv.participantDoctorId,
          participantName: cached.name ?? conv.participantName,
          participantHeadline: cached.headline ?? conv.participantHeadline,
          participantAvatar: cached.avatar ?? conv.participantAvatar,
          participantPhone: cached.phone ?? conv.participantPhone,
        );
      }
      return conv;
    }).toList();
  }

  @override
  Future<Conversation> startConversation({
    required String participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
  }) async {
    final res = await remoteDataSource.startConversation(participantUserId);

    cacheParticipant(
      conversationId: res.conversationId,
      participantUserId: participantUserId,
      participantDoctorId: participantDoctorId,
      participantName: participantName,
      participantHeadline: participantHeadline,
      participantAvatar: participantAvatar,
      participantPhone: participantPhone,
    );

    return Conversation(
      id: res.conversationId,
      participantUserId: participantUserId,
      participantDoctorId: participantDoctorId,
      participantName: participantName,
      participantHeadline: participantHeadline,
      participantAvatar: participantAvatar,
      participantPhone: participantPhone,
    );
  }

  @override
  Future<List<ChatMessage>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    final res = await remoteDataSource.getMessages(
      conversationId,
      page: page,
      pageSize: pageSize,
    );
    return res.messages;
  }

  @override
  Future<ChatMessage> sendMessage(
    String conversationId,
    String content, {
    String messageType = 'TEXT',
  }) async {
    final res = await remoteDataSource.sendMessage(
      conversationId,
      content,
      messageType: messageType,
    );
    return ChatMessage(
      id: res.id,
      conversationId: conversationId,
      senderId: '', // Filled by caller or BLoC from current user
      content: content,
      messageType: messageType,
      createdAt: res.createdAt,
    );
  }

  @override
  Future<bool> markAsRead(String conversationId) {
    return remoteDataSource.markAsRead(conversationId);
  }

  @override
  Future<bool> blockConversation(String conversationId) {
    return remoteDataSource.blockConversation(conversationId);
  }

  @override
  Future<bool> unblockConversation(String conversationId) {
    return remoteDataSource.unblockConversation(conversationId);
  }

  @override
  Future<bool> reportConversation(
    String conversationId, {
    String reason = 'SPAM',
  }) {
    return remoteDataSource.reportConversation(conversationId, reason: reason);
  }
}
