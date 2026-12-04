import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';

/// Model representing a conversation item from `/api/v1/messages/conversations/`.
class ConversationModel extends Conversation {
  const ConversationModel({
    required super.id,
    super.type = 'DIRECT',
    super.lastMessage,
    super.lastMessageAt,
    super.lastReadAt,
    super.participantUserId,
    super.participantDoctorId,
    super.participantName,
    super.participantHeadline,
    super.participantAvatar,
    super.participantPhone,
    super.isBlocked = false,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      try {
        return DateTime.parse(val.toString()).toLocal();
      } catch (_) {
        return null;
      }
    }

    return ConversationModel(
      id: json['conversation_id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'DIRECT',
      lastMessage: json['last_message']?.toString(),
      lastMessageAt: parseDate(json['last_message_at']),
      lastReadAt: parseDate(json['last_read_at']),
      participantUserId: json['participant_user_id']?.toString(),
      participantDoctorId: json['participant_doctor_id']?.toString(),
      participantName: json['participant_name']?.toString(),
      participantHeadline: json['participant_headline']?.toString(),
      participantAvatar: json['participant_avatar']?.toString(),
      participantPhone: json['participant_phone']?.toString(),
      isBlocked: json['is_blocked'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversation_id': id,
      'type': type,
      if (lastMessage != null) 'last_message': lastMessage,
      if (lastMessageAt != null)
        'last_message_at': lastMessageAt!.toUtc().toIso8601String(),
      if (lastReadAt != null)
        'last_read_at': lastReadAt!.toUtc().toIso8601String(),
      if (participantUserId != null) 'participant_user_id': participantUserId,
      if (participantDoctorId != null)
        'participant_doctor_id': participantDoctorId,
      if (participantName != null) 'participant_name': participantName,
      if (participantHeadline != null)
        'participant_headline': participantHeadline,
      if (participantAvatar != null) 'participant_avatar': participantAvatar,
      if (participantPhone != null) 'participant_phone': participantPhone,
      'is_blocked': isBlocked,
    };
  }
}

/// Model representing a single chat message from `/api/v1/messages/conversations/{id}/messages/`.
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.conversationId,
    required super.senderId,
    required super.content,
    super.messageType = 'TEXT',
    super.fileId,
    required super.createdAt,
    super.isPending = false,
    super.isFailed = false,
  });

  factory ChatMessageModel.fromJson(
    Map<String, dynamic> json, {
    String? conversationId,
  }) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['created_at'].toString()).toLocal();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return ChatMessageModel(
      id: json['id']?.toString() ?? '',
      conversationId:
          conversationId ?? json['conversation_id']?.toString() ?? '',
      senderId: json['sender_id']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      messageType: json['message_type']?.toString() ?? 'TEXT',
      fileId: json['file_id']?.toString(),
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content': content,
      'message_type': messageType,
      if (fileId != null) 'file_id': fileId,
      'created_at': createdAt.toUtc().toIso8601String(),
    };
  }
}

/// Response model for `GET /api/v1/messages/conversations/{id}/messages/`.
class MessagesResponseModel {
  final int total;
  final int page;
  final List<ChatMessageModel> messages;

  const MessagesResponseModel({
    required this.total,
    required this.page,
    required this.messages,
  });

  factory MessagesResponseModel.fromJson(
    Map<String, dynamic> json, {
    String? conversationId,
  }) {
    final rawMessages = json['messages'] as List<dynamic>? ?? [];
    final messages = rawMessages
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => ChatMessageModel.fromJson(m, conversationId: conversationId),
        )
        .toList();

    return MessagesResponseModel(
      total: _parseInt(json['total']),
      page: _parseInt(json['page'], defaultValue: 1),
      messages: messages,
    );
  }

  static int _parseInt(dynamic val, {int defaultValue = 0}) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? defaultValue;
    return defaultValue;
  }
}

/// Result of starting or retrieving a conversation via `POST /api/v1/messages/conversations/`.
class ConversationCreateOutModel {
  final String conversationId;
  final bool existing;

  const ConversationCreateOutModel({
    required this.conversationId,
    required this.existing,
  });

  factory ConversationCreateOutModel.fromJson(Map<String, dynamic> json) {
    return ConversationCreateOutModel(
      conversationId: json['conversation_id']?.toString() ?? '',
      existing: json['existing'] == true,
    );
  }
}

/// Result of sending a message via `POST /api/v1/messages/conversations/{id}/messages/`.
class SendMessageOutModel {
  final String id;
  final DateTime createdAt;

  const SendMessageOutModel({required this.id, required this.createdAt});

  factory SendMessageOutModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['created_at'].toString()).toLocal();
    } catch (_) {
      parsedDate = DateTime.now();
    }
    return SendMessageOutModel(
      id: json['id']?.toString() ?? '',
      createdAt: parsedDate,
    );
  }
}
