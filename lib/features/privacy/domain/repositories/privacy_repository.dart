import '../entities/blocked_user.dart';
import '../entities/notification_preferences.dart';
import '../entities/privacy_settings.dart';

abstract class PrivacyRepository {
  Future<PrivacySettings> getPrivacySettings();

  Future<PrivacySettings> updatePrivacySettings({
    String? profileVisibility,
    String? careerVisibility,
  });

  Future<NotificationPreferencesEntity> getNotificationPreferences();

  Future<NotificationPreferencesEntity> updateNotificationPreferences(
    Map<String, bool> preferences,
  );

  Future<List<BlockedUser>> listBlockedUsers();

  Future<void> unblockUser(String userId);

  Future<void> blockUser(String userId);

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });

  Future<bool> getMfaStatus();

  Future<void> disableMfa(String code);

  Future<void> deleteAccount();
}
