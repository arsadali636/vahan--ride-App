import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/blocked_user_model.dart';
import '../models/notification_preferences_model.dart';
import '../models/privacy_settings_model.dart';

abstract class PrivacyRemoteDataSource {
  Future<PrivacySettingsModel> getPrivacySettings();

  Future<PrivacySettingsModel> updatePrivacySettings(
    PrivacySettingsModel request,
  );

  Future<NotificationPreferencesModel> getNotificationPreferences();

  Future<NotificationPreferencesModel> updateNotificationPreferences(
    NotificationPreferencesModel request,
  );

  Future<List<BlockedUserModel>> listBlockedUsers();

  Future<void> unblockUser(String userId);

  Future<void> blockUser(String userId);

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });

  Future<Map<String, dynamic>> getMfaStatus();

  Future<void> disableMfa(String code);

  Future<void> deleteAccount();
}

class PrivacyRemoteDataSourceImpl implements PrivacyRemoteDataSource {
  final ApiClient apiClient;

  PrivacyRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PrivacySettingsModel> getPrivacySettings() async {
    final data = await apiClient.get(ApiEndpoints.doctorPrivacy);
    return PrivacySettingsModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<PrivacySettingsModel> updatePrivacySettings(
    PrivacySettingsModel request,
  ) async {
    final data = await apiClient.put(
      ApiEndpoints.doctorPrivacy,
      data: request.toJson(),
    );
    return PrivacySettingsModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<NotificationPreferencesModel> getNotificationPreferences() async {
    final data = await apiClient.get(ApiEndpoints.notificationPreferences);
    return NotificationPreferencesModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );
  }

  @override
  Future<NotificationPreferencesModel> updateNotificationPreferences(
    NotificationPreferencesModel request,
  ) async {
    final data = await apiClient.put(
      ApiEndpoints.notificationPreferences,
      data: request.toJson(),
    );
    return NotificationPreferencesModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );
  }

  @override
  Future<List<BlockedUserModel>> listBlockedUsers() async {
    final data = await apiClient.get(ApiEndpoints.networkBlocked);
    final list = data is List
        ? data
        : (data is Map && data['items'] is List
              ? data['items'] as List
              : const []);
    return list
        .map(
          (e) => BlockedUserModel.fromJson((e as Map).cast<String, dynamic>()),
        )
        .toList();
  }

  @override
  Future<void> unblockUser(String userId) async {
    await apiClient.delete(ApiEndpoints.networkBlockUser(userId));
  }

  @override
  Future<void> blockUser(String userId) async {
    await apiClient.post(ApiEndpoints.networkBlockUser(userId));
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await apiClient.post(
      ApiEndpoints.authPasswordChange,
      data: {'old_password': oldPassword, 'new_password': newPassword},
    );
  }

  @override
  Future<Map<String, dynamic>> getMfaStatus() async {
    final data = await apiClient.get(ApiEndpoints.authMfaStatus);
    return (data as Map? ?? const {}).cast<String, dynamic>();
  }

  @override
  Future<void> disableMfa(String code) async {
    await apiClient.post(ApiEndpoints.authMfaDisable, data: {'code': code});
  }

  @override
  Future<void> deleteAccount() async {
    await apiClient.delete(ApiEndpoints.accountDelete);
  }
}
