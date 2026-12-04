import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/blocked_user.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/entities/privacy_settings.dart';

enum PrivacyStatus {
  initial,
  loading,
  loaded,
  submitting,
  success,
  failure,
  accountDeleted,
}

class PrivacyState extends Equatable {
  final PrivacyStatus status;
  final PrivacySettings? settings;
  final NotificationPreferencesEntity? notificationPreferences;
  final List<BlockedUser> blockedUsers;
  final bool isMfaEnabled;
  final Failure? failure;
  final String? message;

  const PrivacyState({
    this.status = PrivacyStatus.initial,
    this.settings,
    this.notificationPreferences,
    this.blockedUsers = const [],
    this.isMfaEnabled = false,
    this.failure,
    this.message,
  });

  bool get isLoading => status == PrivacyStatus.loading;
  bool get isSubmitting => status == PrivacyStatus.submitting;

  PrivacyState copyWith({
    PrivacyStatus? status,
    PrivacySettings? settings,
    NotificationPreferencesEntity? notificationPreferences,
    List<BlockedUser>? blockedUsers,
    bool? isMfaEnabled,
    Failure? failure,
    String? message,
    bool clearFailure = false,
  }) {
    return PrivacyState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      isMfaEnabled: isMfaEnabled ?? this.isMfaEnabled,
      failure: clearFailure ? null : (failure ?? this.failure),
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    settings,
    notificationPreferences,
    blockedUsers,
    isMfaEnabled,
    failure,
    message,
  ];
}
