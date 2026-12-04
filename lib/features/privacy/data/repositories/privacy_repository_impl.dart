import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/blocked_user.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/entities/privacy_settings.dart';
import '../../domain/repositories/privacy_repository.dart';
import '../datasources/privacy_remote_data_source.dart';
import '../models/notification_preferences_model.dart';
import '../models/privacy_settings_model.dart';

class PrivacyRepositoryImpl implements PrivacyRepository {
  final PrivacyRemoteDataSource remoteDataSource;

  PrivacyRepositoryImpl({required this.remoteDataSource});

  @override
  Future<PrivacySettings> getPrivacySettings() async {
    try {
      final model = await remoteDataSource.getPrivacySettings();
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<PrivacySettings> updatePrivacySettings({
    String? profileVisibility,
    String? careerVisibility,
  }) async {
    try {
      final model = await remoteDataSource.updatePrivacySettings(
        PrivacySettingsModel(
          profileVisibility: profileVisibility,
          careerVisibility: careerVisibility,
        ),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<NotificationPreferencesEntity> getNotificationPreferences() async {
    try {
      final model = await remoteDataSource.getNotificationPreferences();
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<NotificationPreferencesEntity> updateNotificationPreferences(
    Map<String, bool> preferences,
  ) async {
    try {
      final model = await remoteDataSource.updateNotificationPreferences(
        NotificationPreferencesModel(preferences: preferences),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<List<BlockedUser>> listBlockedUsers() async {
    try {
      final models = await remoteDataSource.listBlockedUsers();
      return models.map((m) => m.toEntity()).toList();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> unblockUser(String userId) async {
    try {
      await remoteDataSource.unblockUser(userId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> blockUser(String userId) async {
    try {
      await remoteDataSource.blockUser(userId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await remoteDataSource.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> getMfaStatus() async {
    try {
      final data = await remoteDataSource.getMfaStatus();
      return data['enabled'] as bool? ?? data['mfa_enabled'] as bool? ?? false;
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> disableMfa(String code) async {
    try {
      await remoteDataSource.disableMfa(code);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await remoteDataSource.deleteAccount();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }
}
