import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/privacy_repository.dart';
import 'privacy_event.dart';
import 'privacy_state.dart';

class PrivacyBloc extends Bloc<PrivacyEvent, PrivacyState> {
  final PrivacyRepository repository;

  PrivacyBloc({required this.repository}) : super(const PrivacyState()) {
    on<PrivacyLoadRequested>(_onLoadRequested);
    on<PrivacyVisibilityUpdated>(_onVisibilityUpdated);
    on<NotificationPreferenceToggled>(_onNotificationPreferenceToggled);
    on<UserUnblockRequested>(_onUserUnblockRequested);
    on<ChangePasswordRequested>(_onChangePasswordRequested);
    on<DeleteAccountRequested>(_onDeleteAccountRequested);
  }

  Future<void> _onLoadRequested(
    PrivacyLoadRequested event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(state.copyWith(status: PrivacyStatus.loading, clearFailure: true));
    try {
      final settings = await repository.getPrivacySettings();
      final notifs = await repository.getNotificationPreferences();
      final blocked = await repository.listBlockedUsers();
      final mfa = await repository.getMfaStatus();

      emit(
        state.copyWith(
          status: PrivacyStatus.loaded,
          settings: settings,
          notificationPreferences: notifs,
          blockedUsers: blocked,
          isMfaEnabled: mfa,
          message: null,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: PrivacyStatus.failure, failure: e));
    } catch (e) {
      emit(
        state.copyWith(
          status: PrivacyStatus.failure,
          failure: UnexpectedFailure(e.toString()),
        ),
      );
    }
  }

  Future<void> _onVisibilityUpdated(
    PrivacyVisibilityUpdated event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(state.copyWith(status: PrivacyStatus.submitting, clearFailure: true));
    try {
      final updated = await repository.updatePrivacySettings(
        profileVisibility: event.profileVisibility,
        careerVisibility: event.careerVisibility,
      );
      emit(
        state.copyWith(
          status: PrivacyStatus.success,
          settings: updated,
          message: 'Privacy settings updated',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: PrivacyStatus.failure, failure: e));
    } catch (e) {
      emit(
        state.copyWith(
          status: PrivacyStatus.failure,
          failure: UnexpectedFailure(e.toString()),
        ),
      );
    }
  }

  Future<void> _onNotificationPreferenceToggled(
    NotificationPreferenceToggled event,
    Emitter<PrivacyState> emit,
  ) async {
    final currentMap = Map<String, bool>.from(
      state.notificationPreferences?.preferences ?? {},
    );
    currentMap[event.key] = event.value;

    try {
      final updated = await repository.updateNotificationPreferences(
        currentMap,
      );
      emit(
        state.copyWith(
          notificationPreferences: updated,
          message: 'Notification preference saved',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: PrivacyStatus.failure, failure: e));
    } catch (e) {
      emit(
        state.copyWith(
          status: PrivacyStatus.failure,
          failure: UnexpectedFailure(e.toString()),
        ),
      );
    }
  }

  Future<void> _onUserUnblockRequested(
    UserUnblockRequested event,
    Emitter<PrivacyState> emit,
  ) async {
    try {
      await repository.unblockUser(event.userId);
      final blocked = await repository.listBlockedUsers();
      emit(
        state.copyWith(
          status: PrivacyStatus.success,
          blockedUsers: blocked,
          message: 'User unblocked',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: PrivacyStatus.failure, failure: e));
    } catch (e) {
      emit(
        state.copyWith(
          status: PrivacyStatus.failure,
          failure: UnexpectedFailure(e.toString()),
        ),
      );
    }
  }

  Future<void> _onChangePasswordRequested(
    ChangePasswordRequested event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(state.copyWith(status: PrivacyStatus.submitting, clearFailure: true));
    try {
      await repository.changePassword(
        oldPassword: event.oldPassword,
        newPassword: event.newPassword,
      );
      emit(
        state.copyWith(
          status: PrivacyStatus.success,
          message: 'Password changed successfully',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: PrivacyStatus.failure, failure: e));
    } catch (e) {
      emit(
        state.copyWith(
          status: PrivacyStatus.failure,
          failure: UnexpectedFailure(e.toString()),
        ),
      );
    }
  }

  Future<void> _onDeleteAccountRequested(
    DeleteAccountRequested event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(state.copyWith(status: PrivacyStatus.submitting, clearFailure: true));
    try {
      await repository.deleteAccount();
      emit(
        state.copyWith(
          status: PrivacyStatus.accountDeleted,
          message: 'Account deleted permanently',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: PrivacyStatus.failure, failure: e));
    } catch (e) {
      emit(
        state.copyWith(
          status: PrivacyStatus.failure,
          failure: UnexpectedFailure(e.toString()),
        ),
      );
    }
  }
}
