import 'package:equatable/equatable.dart';

/// Domain entity representing a blocked user.
class BlockedUser extends Equatable {
  final String userId;
  final String name;
  final String? headline;
  final String? profilePhoto;

  const BlockedUser({
    required this.userId,
    required this.name,
    this.headline,
    this.profilePhoto,
  });

  @override
  List<Object?> get props => [userId, name, headline, profilePhoto];
}
