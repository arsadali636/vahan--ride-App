import 'package:equatable/equatable.dart';

import '../../domain/entities/availability_slot.dart';
import '../../domain/entities/shift_requirement.dart';

abstract class AvailabilityEvent extends Equatable {
  const AvailabilityEvent();

  @override
  List<Object?> get props => [];
}

class AvailabilityLoadRequested extends AvailabilityEvent {
  const AvailabilityLoadRequested();
}

class AvailabilityTabChanged extends AvailabilityEvent {
  final int tabIndex;

  const AvailabilityTabChanged(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}

class AvailabilityFilterChanged extends AvailabilityEvent {
  final String? availabilityType;
  final String? urgency;

  const AvailabilityFilterChanged({this.availabilityType, this.urgency});

  @override
  List<Object?> get props => [availabilityType, urgency];
}

class ShiftRequirementsLoadRequested extends AvailabilityEvent {
  final String? urgency;
  final String? city;

  const ShiftRequirementsLoadRequested({this.urgency, this.city});

  @override
  List<Object?> get props => [urgency, city];
}

class ShiftRequirementApplyRequested extends AvailabilityEvent {
  final String requirementId;

  const ShiftRequirementApplyRequested(this.requirementId);

  @override
  List<Object?> get props => [requirementId];
}

class ShiftRequirementPostRequested extends AvailabilityEvent {
  final ShiftRequirement requirement;

  const ShiftRequirementPostRequested(this.requirement);

  @override
  List<Object?> get props => [requirement];
}

class AvailableDoctorsLoadRequested extends AvailabilityEvent {
  final String? availabilityType;
  final String? city;

  const AvailableDoctorsLoadRequested({this.availabilityType, this.city});

  @override
  List<Object?> get props => [availabilityType, city];
}

class DoctorAvailabilityRequestSent extends AvailabilityEvent {
  final String doctorId;
  final String doctorName;

  const DoctorAvailabilityRequestSent({
    required this.doctorId,
    required this.doctorName,
  });

  @override
  List<Object?> get props => [doctorId, doctorName];
}

class AvailabilityCreateScheduleRequested extends AvailabilityEvent {
  final String availabilityType;
  final String availableFrom;
  final String availableUntil;
  final List<AvailabilitySlot> slots;
  final String? minimumCompensation;
  final String currency;
  final String? notes;

  const AvailabilityCreateScheduleRequested({
    required this.availabilityType,
    required this.availableFrom,
    required this.availableUntil,
    this.slots = const [],
    this.minimumCompensation,
    this.currency = 'INR',
    this.notes,
  });

  @override
  List<Object?> get props => [
    availabilityType,
    availableFrom,
    availableUntil,
    slots,
    minimumCompensation,
    currency,
    notes,
  ];
}

class AvailabilityCreateSlotRequested extends AvailabilityEvent {
  final String availabilityId;
  final String slotDate;
  final String startTime;
  final String endTime;

  const AvailabilityCreateSlotRequested({
    required this.availabilityId,
    required this.slotDate,
    required this.startTime,
    required this.endTime,
  });

  @override
  List<Object?> get props => [availabilityId, slotDate, startTime, endTime];
}

class AvailabilityUpdatePreferencesRequested extends AvailabilityEvent {
  final List<String> preferredAvailabilityTypes;
  final int? preferredRadiusKm;
  final String? minimumCompensation;
  final String currency;
  final bool autoAccept;

  const AvailabilityUpdatePreferencesRequested({
    this.preferredAvailabilityTypes = const [],
    this.preferredRadiusKm,
    this.minimumCompensation,
    this.currency = 'INR',
    this.autoAccept = false,
  });

  @override
  List<Object?> get props => [
    preferredAvailabilityTypes,
    preferredRadiusKm,
    minimumCompensation,
    currency,
    autoAccept,
  ];
}

class ShiftRequestRespondRequested extends AvailabilityEvent {
  final String requestId;
  final bool accept;

  const ShiftRequestRespondRequested({
    required this.requestId,
    required this.accept,
  });

  @override
  List<Object?> get props => [requestId, accept];
}

class AvailabilityDeleteRequested extends AvailabilityEvent {
  final String availabilityId;

  const AvailabilityDeleteRequested(this.availabilityId);

  @override
  List<Object?> get props => [availabilityId];
}

class AvailabilityUpdateScheduleRequested extends AvailabilityEvent {
  final String availabilityId;
  final Map<String, dynamic> update;

  const AvailabilityUpdateScheduleRequested({
    required this.availabilityId,
    required this.update,
  });

  @override
  List<Object?> get props => [availabilityId, update];
}

class AvailabilityUpdateSlotRequested extends AvailabilityEvent {
  final String slotId;
  final String slotDate;
  final String startTime;
  final String endTime;

  const AvailabilityUpdateSlotRequested({
    required this.slotId,
    required this.slotDate,
    required this.startTime,
    required this.endTime,
  });

  @override
  List<Object?> get props => [slotId, slotDate, startTime, endTime];
}

class AvailabilityDeleteSlotRequested extends AvailabilityEvent {
  final String slotId;

  const AvailabilityDeleteSlotRequested(this.slotId);

  @override
  List<Object?> get props => [slotId];
}
