import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/features/privacy/data/datasources/privacy_remote_data_source.dart';
import 'package:doc_connect_app/features/privacy/data/models/blocked_user_model.dart';
import 'package:doc_connect_app/features/privacy/data/models/notification_preferences_model.dart';
import 'package:doc_connect_app/features/privacy/data/models/privacy_settings_model.dart';
import 'package:doc_connect_app/features/privacy/data/repositories/privacy_repository_impl.dart';

class _FakePrivacyRemoteDataSource implements PrivacyRemoteDataSource {
  bool passwordChanged = false;
  bool accountDeleted = false;

  @override
  Future<PrivacySettingsModel> getPrivacySettings() async {
    return const PrivacySettingsModel(
      profileVisibility: 'DOCTORS_ONLY',
      careerVisibility: 'VERIFIED_HOSPITALS_ONLY',
    );
  }

  @override
  Future<PrivacySettingsModel> updatePrivacySettings(
    PrivacySettingsModel request,
  ) async {
    return request;
  }

  @override
  Future<NotificationPreferencesModel> getNotificationPreferences() async {
    return const NotificationPreferencesModel(
      preferences: {
        'job_alerts': true,
        'shift_requests': true,
        'messages': true,
      },
    );
  }

  @override
  Future<NotificationPreferencesModel> updateNotificationPreferences(
    NotificationPreferencesModel request,
  ) async {
    return request;
  }

  @override
  Future<List<BlockedUserModel>> listBlockedUsers() async {
    return const [
      BlockedUserModel(
        userId: 'blocked-1',
        name: 'Unverified Recruiter',
        headline: 'Staffing agency',
      ),
    ];
  }

  @override
  Future<void> unblockUser(String userId) async {}

  @override
  Future<void> blockUser(String userId) async {}

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    passwordChanged = true;
  }

  @override
  Future<Map<String, dynamic>> getMfaStatus() async {
    return {'enabled': true};
  }

  @override
  Future<void> disableMfa(String code) async {}

  @override
  Future<void> deleteAccount() async {
    accountDeleted = true;
  }
}

void main() {
  group('PrivacySettingsModel & NotificationPreferencesModel', () {
    test('PrivacySettingsModel serializes correctly', () {
      final json = {
        'profile_visibility': 'CONNECTIONS_ONLY',
        'career_visibility': 'HIDDEN',
      };
      final model = PrivacySettingsModel.fromJson(json);
      expect(model.profileVisibility, 'CONNECTIONS_ONLY');
      expect(model.careerVisibility, 'HIDDEN');
      expect(model.toJson(), json);
    });

    test('NotificationPreferencesModel handles map values safely', () {
      final json = {
        'preferences': {'job_alerts': true, 'shift_requests': false},
      };
      final model = NotificationPreferencesModel.fromJson(json);
      final entity = model.toEntity();
      expect(entity.isEnabled('job_alerts'), isTrue);
      expect(entity.isEnabled('shift_requests'), isFalse);
      expect(entity.isEnabled('unknown_key', defaultValue: false), isFalse);
    });
  });

  group('PrivacyRepositoryImpl', () {
    late _FakePrivacyRemoteDataSource fakeDataSource;
    late PrivacyRepositoryImpl repository;

    setUp(() {
      fakeDataSource = _FakePrivacyRemoteDataSource();
      repository = PrivacyRepositoryImpl(remoteDataSource: fakeDataSource);
    });

    test('getPrivacySettings returns mapped entity', () async {
      final settings = await repository.getPrivacySettings();
      expect(settings.profileVisibility, 'DOCTORS_ONLY');
      expect(settings.careerVisibility, 'VERIFIED_HOSPITALS_ONLY');
    });

    test('listBlockedUsers returns blocked user entries', () async {
      final blocked = await repository.listBlockedUsers();
      expect(blocked.length, 1);
      expect(blocked.first.name, 'Unverified Recruiter');
    });

    test(
      'changePassword and deleteAccount invoke server data source',
      () async {
        await repository.changePassword(
          oldPassword: 'oldPassword123',
          newPassword: 'newPassword456',
        );
        expect(fakeDataSource.passwordChanged, isTrue);

        await repository.deleteAccount();
        expect(fakeDataSource.accountDeleted, isTrue);
      },
    );
  });
}
