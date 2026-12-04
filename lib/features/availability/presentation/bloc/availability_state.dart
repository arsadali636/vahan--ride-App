import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/availability_item.dart';
import '../../domain/entities/availability_preferences.dart';
import '../../domain/entities/shift_request.dart';
import '../../domain/entities/shift_requirement.dart';

enum AvailabilityStatus {
  initial,
  loading,
  loaded,
  submitting,
  success,
  failure,
}

class AvailabilityState extends Equatable {
  final AvailabilityStatus status;
  final int
  activeTab; // 0: Doctor Availability, 1: Shift Requirements, 2: My Posts
  final List<AvailabilityItem> availabilities;
  final List<ShiftRequirement> shiftRequirements;
  final List<Map<String, dynamic>> availableDoctors;
  final AvailabilityPreferencesEntity? preferences;
  final List<ShiftRequestEntity> shiftRequests;
  final String? filterAvailabilityType;
  final String? filterUrgency;
  final Set<String> appliedShiftIds;
  final Set<String> requestedDoctorIds;
  final Failure? failure;
  final String? message;

  const AvailabilityState({
    this.status = AvailabilityStatus.initial,
    this.activeTab = 0,
    this.availabilities = const [],
    this.shiftRequirements = const [],
    this.availableDoctors = const [],
    this.preferences,
    this.shiftRequests = const [],
    this.filterAvailabilityType,
    this.filterUrgency,
    this.appliedShiftIds = const {},
    this.requestedDoctorIds = const {},
    this.failure,
    this.message,
  });

  bool get isLoading => status == AvailabilityStatus.loading;
  bool get isSubmitting => status == AvailabilityStatus.submitting;

  List<ShiftRequestEntity> get pendingShiftRequests =>
      shiftRequests.where((r) => r.status.toUpperCase() == 'PENDING').toList();

  List<ShiftRequestEntity> get awaitingConfirmationShiftRequests =>
      shiftRequests.where((r) => r.isAwaitingConfirmation).toList();

  List<ShiftRequestEntity> get confirmedShiftRequests =>
      shiftRequests.where((r) => r.isConfirmed).toList();

  AvailabilityState copyWith({
    AvailabilityStatus? status,
    int? activeTab,
    List<AvailabilityItem>? availabilities,
    List<ShiftRequirement>? shiftRequirements,
    List<Map<String, dynamic>>? availableDoctors,
    AvailabilityPreferencesEntity? preferences,
    List<ShiftRequestEntity>? shiftRequests,
    String? filterAvailabilityType,
    bool clearFilterAvailabilityType = false,
    String? filterUrgency,
    bool clearFilterUrgency = false,
    Set<String>? appliedShiftIds,
    Set<String>? requestedDoctorIds,
    Failure? failure,
    String? message,
    bool clearFailure = false,
  }) {
    return AvailabilityState(
      status: status ?? this.status,
      activeTab: activeTab ?? this.activeTab,
      availabilities: availabilities ?? this.availabilities,
      shiftRequirements: shiftRequirements ?? this.shiftRequirements,
      availableDoctors: availableDoctors ?? this.availableDoctors,
      preferences: preferences ?? this.preferences,
      shiftRequests: shiftRequests ?? this.shiftRequests,
      filterAvailabilityType: clearFilterAvailabilityType
          ? null
          : (filterAvailabilityType ?? this.filterAvailabilityType),
      filterUrgency: clearFilterUrgency
          ? null
          : (filterUrgency ?? this.filterUrgency),
      appliedShiftIds: appliedShiftIds ?? this.appliedShiftIds,
      requestedDoctorIds: requestedDoctorIds ?? this.requestedDoctorIds,
      failure: clearFailure ? null : (failure ?? this.failure),
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeTab,
    availabilities,
    shiftRequirements,
    availableDoctors,
    preferences,
    shiftRequests,
    filterAvailabilityType,
    filterUrgency,
    appliedShiftIds,
    requestedDoctorIds,
    failure,
    message,
  ];
}
