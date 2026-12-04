import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/privacy/domain/entities/blocked_user.dart';
import 'package:doc_connect_app/features/privacy/domain/entities/notification_preferences.dart';
import 'package:doc_connect_app/features/privacy/domain/entities/privacy_settings.dart';
import 'package:doc_connect_app/features/privacy/domain/repositories/privacy_repository.dart';
import 'package:doc_connect_app/features/privacy/presentation/bloc/privacy_bloc.dart';
import 'package:doc_connect_app/features/privacy/presentation/bloc/privacy_event.dart';
import 'package:doc_connect_app/features/privacy/presentation/bloc/privacy_state.dart';
import 'package:doc_connect_app/features/privacy/presentation/pages/privacy_visibility_page.dart';
import 'package:doc_connect_app/features/privacy/presentation/pages/settings_page.dart';

class _FakePrivacyRepo implements PrivacyRepository {
  PrivacySettings settings = const PrivacySettings(
    profileVisibility: 'EVERYONE',
    careerVisibility: 'VERIFIED_HOSPITALS_ONLY',
  );

  NotificationPreferencesEntity notifs = const NotificationPreferencesEntity(
    preferences: {'email_enabled': true, 'push_enabled': true},
  );

  List<BlockedUser> blocked = [
    const BlockedUser(
      userId: 'user-99',
      name: 'Spam User',
      headline: 'Unwanted Contact',
    ),
  ];

  @override
  Future<PrivacySettings> getPrivacySettings() async => settings;

  @override
  Future<PrivacySettings> updatePrivacySettings({
    String? profileVisibility,
    String? careerVisibility,
  }) async {
    settings = PrivacySettings(
      profileVisibility: profileVisibility ?? settings.profileVisibility,
      careerVisibility: careerVisibility ?? settings.careerVisibility,
    );
    return settings;
  }

  @override
  Future<NotificationPreferencesEntity> getNotificationPreferences() async =>
      notifs;

  @override
  Future<NotificationPreferencesEntity> updateNotificationPreferences(
    Map<String, bool> preferences,
  ) async {
    notifs = NotificationPreferencesEntity(preferences: preferences);
    return notifs;
  }

  @override
  Future<List<BlockedUser>> listBlockedUsers() async => blocked;

  @override
  Future<void> unblockUser(String userId) async {
    blocked.removeWhere((u) => u.userId == userId);
  }

  @override
  Future<void> blockUser(String userId) async {}

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {}

  @override
  Future<bool> getMfaStatus() async => true;

  @override
  Future<void> disableMfa(String code) async {}

  @override
  Future<void> deleteAccount() async {}
}

void main() {
  test('PrivacyBloc loads settings and updates visibility', () async {
    final repo = _FakePrivacyRepo();
    final bloc = PrivacyBloc(repository: repo);

    bloc.add(const PrivacyLoadRequested());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate<PrivacyState>((s) => s.status == PrivacyStatus.loading),
        predicate<PrivacyState>(
          (s) =>
              s.status == PrivacyStatus.loaded &&
              s.settings?.profileVisibility == 'EVERYONE' &&
              s.isMfaEnabled == true,
        ),
      ]),
    );

    bloc.add(const PrivacyVisibilityUpdated(profileVisibility: 'DOCTORS_ONLY'));

    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate<PrivacyState>((s) => s.status == PrivacyStatus.submitting),
        predicate<PrivacyState>(
          (s) =>
              s.status == PrivacyStatus.success &&
              s.settings?.profileVisibility == 'DOCTORS_ONLY',
        ),
      ]),
    );

    await bloc.close();
  });

  testWidgets('PrivacyVisibilityPage renders sections and options', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakePrivacyRepo();
    final bloc = PrivacyBloc(repository: repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(home: PrivacyVisibilityPage(bloc: bloc)),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Privacy & Visibility'), findsOneWidget);
    expect(find.text('Profile Visibility'), findsOneWidget);
    expect(find.text('Career Opportunity Visibility'), findsOneWidget);
    expect(find.text('Everyone'), findsOneWidget);
    expect(find.text('Doctors Only'), findsOneWidget);
    expect(find.text('Connections Only'), findsOneWidget);
  });

  testWidgets('SettingsPage renders security, privacy and delete options', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakePrivacyRepo();
    final bloc = PrivacyBloc(repository: repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(MaterialApp(home: SettingsPage(bloc: bloc)));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Settings & Security'), findsOneWidget);
    expect(find.text('Profile & Career Visibility'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Delete Account'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
    expect(find.text('ENABLED'), findsOneWidget);
  });
}
