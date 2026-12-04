import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/availability_item.dart';
import '../../domain/entities/availability_preferences.dart';
import '../../domain/entities/shift_request.dart';
import '../../domain/repositories/availability_repository.dart';
import 'availability_event.dart';
import 'availability_state.dart';

class AvailabilityBloc extends Bloc<AvailabilityEvent, AvailabilityState> {
  final AvailabilityRepository repository;

  AvailabilityBloc({required this.repository})
    : super(const AvailabilityState()) {
    on<AvailabilityLoadRequested>(_onLoadRequested);
    on<AvailabilityTabChanged>(_onTabChanged);
    on<AvailabilityFilterChanged>(_onFilterChanged);
    on<ShiftRequirementsLoadRequested>(_onShiftRequirementsLoadRequested);
    on<ShiftRequirementApplyRequested>(_onShiftRequirementApplyRequested);
    on<ShiftRequirementPostRequested>(_onShiftRequirementPostRequested);
    on<AvailableDoctorsLoadRequested>(_onAvailableDoctorsLoadRequested);
    on<DoctorAvailabilityRequestSent>(_onDoctorAvailabilityRequestSent);
    on<AvailabilityCreateScheduleRequested>(_onCreateScheduleRequested);
    on<AvailabilityCreateSlotRequested>(_onCreateSlotRequested);
    on<AvailabilityUpdatePreferencesRequested>(_onUpdatePreferencesRequested);
    on<ShiftRequestRespondRequested>(_onShiftRequestRespondRequested);
    on<AvailabilityDeleteRequested>(_onDeleteRequested);
    on<AvailabilityUpdateScheduleRequested>(_onUpdateScheduleRequested);
    on<AvailabilityUpdateSlotRequested>(_onUpdateSlotRequested);
    on<AvailabilityDeleteSlotRequested>(_onDeleteSlotRequested);
  }

  Future<void> _onLoadRequested(
    AvailabilityLoadRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.loading, clearFailure: true),
    );
    try {
      List<AvailabilityItem> availabilities = const [];
      AvailabilityPreferencesEntity? preferences;
      List<ShiftRequestEntity> shiftRequests = const [];

      // Doctor-only endpoints (gracefully handle 403 Forbidden for Hospital accounts)
      try {
        availabilities = await repository.listMyAvailabilities();
      } catch (_) {}

      try {
        preferences = await repository.getPreferences();
      } catch (_) {}

      try {
        shiftRequests = await repository.listMyShiftRequests();
      } catch (_) {}

      final shiftRequirements = await repository.listShiftRequirements(
        urgency: state.filterUrgency,
      );
      final availableDoctors = await repository.listAvailableDoctors(
        availabilityType: state.filterAvailabilityType,
      );

      emit(
        state.copyWith(
          status: AvailabilityStatus.loaded,
          availabilities: availabilities,
          preferences: preferences,
          shiftRequests: shiftRequests,
          shiftRequirements: shiftRequirements,
          availableDoctors: availableDoctors,
          message: null,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(
          status: AvailabilityStatus.failure,
          failure: e,
          message: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AvailabilityStatus.failure,
          failure: UnexpectedFailure(e.toString()),
          message: null,
        ),
      );
    }
  }

  void _onTabChanged(
    AvailabilityTabChanged event,
    Emitter<AvailabilityState> emit,
  ) {
    emit(state.copyWith(activeTab: event.tabIndex));
  }

  Future<void> _onFilterChanged(
    AvailabilityFilterChanged event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(
        filterAvailabilityType: event.availabilityType,
        filterUrgency: event.urgency,
        status: AvailabilityStatus.loading,
      ),
    );
    try {
      final shiftRequirements = await repository.listShiftRequirements(
        urgency: event.urgency,
      );
      final availableDoctors = await repository.listAvailableDoctors(
        availabilityType: event.availabilityType,
      );
      emit(
        state.copyWith(
          status: AvailabilityStatus.loaded,
          shiftRequirements: shiftRequirements,
          availableDoctors: availableDoctors,
        ),
      );
    } catch (_) {
      emit(state.copyWith(status: AvailabilityStatus.loaded));
    }
  }

  Future<void> _onShiftRequirementsLoadRequested(
    ShiftRequirementsLoadRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    try {
      final shiftRequirements = await repository.listShiftRequirements(
        urgency: event.urgency ?? state.filterUrgency,
        city: event.city,
      );
      emit(state.copyWith(shiftRequirements: shiftRequirements));
    } catch (_) {}
  }

  Future<void> _onShiftRequirementApplyRequested(
    ShiftRequirementApplyRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    try {
      await repository.requestShift(event.requirementId);
      final updatedApplied = Set<String>.from(state.appliedShiftIds)
        ..add(event.requirementId);
      emit(
        state.copyWith(
          appliedShiftIds: updatedApplied,
          message: 'Shift application submitted successfully!',
        ),
      );
    } on Failure catch (f) {
      final updatedApplied = Set<String>.from(state.appliedShiftIds)
        ..add(event.requirementId);
      emit(state.copyWith(appliedShiftIds: updatedApplied, message: f.message));
    }
  }

  Future<void> _onShiftRequirementPostRequested(
    ShiftRequirementPostRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.postShiftRequirement(event.requirement);
      final updatedList = await repository.listShiftRequirements();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          shiftRequirements: updatedList,
          message: 'Shift requirement posted successfully!',
        ),
      );
    } on Failure catch (f) {
      emit(
        state.copyWith(
          status: AvailabilityStatus.failure,
          failure: f,
          message: f.message,
        ),
      );
    }
  }

  Future<void> _onAvailableDoctorsLoadRequested(
    AvailableDoctorsLoadRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    try {
      final doctors = await repository.listAvailableDoctors(
        availabilityType:
            event.availabilityType ?? state.filterAvailabilityType,
        city: event.city,
      );
      emit(state.copyWith(availableDoctors: doctors));
    } catch (_) {}
  }

  void _onDoctorAvailabilityRequestSent(
    DoctorAvailabilityRequestSent event,
    Emitter<AvailabilityState> emit,
  ) {
    final updated = Set<String>.from(state.requestedDoctorIds)
      ..add(event.doctorId);
    emit(
      state.copyWith(
        requestedDoctorIds: updated,
        message: 'Request sent to ${event.doctorName}',
      ),
    );
  }

  Future<void> _onCreateScheduleRequested(
    AvailabilityCreateScheduleRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.createAvailability(
        availabilityType: event.availabilityType,
        availableFrom: event.availableFrom,
        availableUntil: event.availableUntil,
        slots: event.slots,
        minimumCompensation: event.minimumCompensation,
        currency: event.currency,
        notes: event.notes,
      );
      final availabilities = await repository.listMyAvailabilities();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          availabilities: availabilities,
          message: 'Availability schedule created successfully',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }

  Future<void> _onCreateSlotRequested(
    AvailabilityCreateSlotRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.addSlot(
        availabilityId: event.availabilityId,
        slotDate: event.slotDate,
        startTime: event.startTime,
        endTime: event.endTime,
      );
      final availabilities = await repository.listMyAvailabilities();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          availabilities: availabilities,
          message: 'Slot added',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }

  Future<void> _onUpdatePreferencesRequested(
    AvailabilityUpdatePreferencesRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      final preferences = await repository.updatePreferences(
        preferredAvailabilityTypes: event.preferredAvailabilityTypes,
        preferredRadiusKm: event.preferredRadiusKm,
        minimumCompensation: event.minimumCompensation,
        currency: event.currency,
        autoAccept: event.autoAccept,
      );
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          preferences: preferences,
          message: 'Preferences updated',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }

  Future<void> _onShiftRequestRespondRequested(
    ShiftRequestRespondRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.respondToShiftRequest(
        requestId: event.requestId,
        accept: event.accept,
      );
      final shiftRequests = await repository.listMyShiftRequests();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          shiftRequests: shiftRequests,
          message: event.accept ? 'Shift accepted' : 'Shift declined',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }

  Future<void> _onDeleteRequested(
    AvailabilityDeleteRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.deleteAvailability(event.availabilityId);
      final availabilities = await repository.listMyAvailabilities();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          availabilities: availabilities,
          message: 'Schedule deactivated',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }

  Future<void> _onUpdateScheduleRequested(
    AvailabilityUpdateScheduleRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.updateAvailability(
        availabilityId: event.availabilityId,
        update: event.update,
      );
      final availabilities = await repository.listMyAvailabilities();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          availabilities: availabilities,
          message: 'Schedule updated',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }

  Future<void> _onUpdateSlotRequested(
    AvailabilityUpdateSlotRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.updateSlot(
        slotId: event.slotId,
        slotDate: event.slotDate,
        startTime: event.startTime,
        endTime: event.endTime,
      );
      final availabilities = await repository.listMyAvailabilities();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          availabilities: availabilities,
          message: 'Slot updated',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }

  Future<void> _onDeleteSlotRequested(
    AvailabilityDeleteSlotRequested event,
    Emitter<AvailabilityState> emit,
  ) async {
    emit(
      state.copyWith(status: AvailabilityStatus.submitting, clearFailure: true),
    );
    try {
      await repository.deleteSlot(event.slotId);
      final availabilities = await repository.listMyAvailabilities();
      emit(
        state.copyWith(
          status: AvailabilityStatus.success,
          availabilities: availabilities,
          message: 'Slot removed',
          clearFailure: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: AvailabilityStatus.failure, failure: e));
    }
  }
}
