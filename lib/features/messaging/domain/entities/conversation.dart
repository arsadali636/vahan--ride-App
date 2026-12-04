import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Domain entity representing a direct messaging conversation in DocConnect Pro.
class Conversation extends Equatable {
  final String id;
  final String type;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final DateTime? lastReadAt;
  final String? participantUserId;
  final String? participantDoctorId;
  final String? participantName;
  final String? participantHeadline;
  final String? participantAvatar;
  final String? participantPhone;
  final bool isBlocked;

  const Conversation({
    required this.id,
    this.type = 'DIRECT',
    this.lastMessage,
    this.lastMessageAt,
    this.lastReadAt,
    this.participantUserId,
    this.participantDoctorId,
    this.participantName,
    this.participantHeadline,
    this.participantAvatar,
    this.participantPhone,
    this.isBlocked = false,
  });

  /// Computes whether the conversation has unread messages.
  bool get isUnread {
    if (lastMessage == null || lastMessage!.isEmpty) return false;
    if (lastReadAt == null) return true;
    if (lastMessageAt == null) return false;
    return lastMessageAt!.isAfter(lastReadAt!);
  }

  /// Derives initials for participant avatar fallback.
  String get initials {
    final name = participantName;
    if (name == null || name.trim().isEmpty) return 'D';
    final parts = name
        .replaceAll(RegExp(r'^Dr\.?\s+', caseSensitive: false), '')
        .trim()
        .split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final first = parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '';
      final second = parts[1].isNotEmpty ? parts[1][0].toUpperCase() : '';
      return '$first$second';
    }
    return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : 'D';
  }

  /// Color for participant avatar matching web app styling.
  Color get avatarColor {
    if (participantAvatar != null && participantAvatar!.isNotEmpty) {
      final colorStr = participantAvatar!;
      if (colorStr.startsWith('#')) {
        final hex = colorStr.replaceAll('#', '');
        if (hex.length == 6) {
          final parsed = int.tryParse('0xFF$hex');
          if (parsed != null) return Color(parsed);
        }
      }
    }
    final seed = (participantName ?? id).hashCode;
    const colors = [
      Color(0xFFE16B00), // Orange
      Color(0xFFCC1016), // Red
      Color(0xFF0891B2), // Cyan
      Color(0xFF2563EB), // Blue
      Color(0xFF7C3AED), // Purple
      Color(0xFF059669), // Green
    ];
    return colors[seed.abs() % colors.length];
  }

  Conversation copyWith({
    String? id,
    String? type,
    String? lastMessage,
    DateTime? lastMessageAt,
    DateTime? lastReadAt,
    String? participantUserId,
    String? participantDoctorId,
    String? participantName,
    String? participantHeadline,
    String? participantAvatar,
    String? participantPhone,
    bool? isBlocked,
  }) {
    return Conversation(
      id: id ?? this.id,
      type: type ?? this.type,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      participantUserId: participantUserId ?? this.participantUserId,
      participantDoctorId: participantDoctorId ?? this.participantDoctorId,
      participantName: participantName ?? this.participantName,
      participantHeadline: participantHeadline ?? this.participantHeadline,
      participantAvatar: participantAvatar ?? this.participantAvatar,
      participantPhone: participantPhone ?? this.participantPhone,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    lastMessage,
    lastMessageAt,
    lastReadAt,
    participantUserId,
    participantDoctorId,
    participantName,
    participantHeadline,
    participantAvatar,
    participantPhone,
    isBlocked,
  ];
}
