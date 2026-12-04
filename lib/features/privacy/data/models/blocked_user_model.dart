import 'package:equatable/equatable.dart';

import '../../domain/entities/blocked_user.dart';

/// Wire model for blocked user entries in `/api/v1/network/blocked/`.
class BlockedUserModel extends Equatable {
  final String userId;
  final String name;
  final String? headline;
  final String? profilePhoto;

  const BlockedUserModel({
    required this.userId,
    required this.name,
    this.headline,
    this.profilePhoto,
  });

  factory BlockedUserModel.fromJson(Map<String, dynamic> json) {
    return BlockedUserModel(
      userId: (json['user_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? json['full_name'] ?? 'Blocked User').toString(),
      headline: json['headline'] as String?,
      profilePhoto:
          json['photo_url'] as String? ?? json['photo_file_id'] as String?,
    );
  }

  BlockedUser toEntity() {
    return BlockedUser(
      userId: userId,
      name: name,
      headline: headline,
      profilePhoto: profilePhoto,
    );
  }

  @override
  List<Object?> get props => [userId, name, headline, profilePhoto];
}
