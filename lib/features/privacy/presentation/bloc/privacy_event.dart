import 'package:equatable/equatable.dart';

abstract class PrivacyEvent extends Equatable {
  const PrivacyEvent();

  @override
  List<Object?> get props => [];
}

class PrivacyLoadRequested extends PrivacyEvent {
  const PrivacyLoadRequested();
}

class PrivacyVisibilityUpdated extends PrivacyEvent {
  final String? profileVisibility;
  final String? careerVisibility;

  const PrivacyVisibilityUpdated({
    this.profileVisibility,
    this.careerVisibility,
  });

  @override
  List<Object?> get props => [profileVisibility, careerVisibility];
}

class NotificationPreferenceToggled extends PrivacyEvent {
  final String key;
  final bool value;

  const NotificationPreferenceToggled({required this.key, required this.value});

  @override
  List<Object?> get props => [key, value];
}

class UserUnblockRequested extends PrivacyEvent {
  final String userId;

  const UserUnblockRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class ChangePasswordRequested extends PrivacyEvent {
  final String oldPassword;
  final String newPassword;

  const ChangePasswordRequested({
    required this.oldPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [oldPassword, newPassword];
}

class DeleteAccountRequested extends PrivacyEvent {
  const DeleteAccountRequested();
}
