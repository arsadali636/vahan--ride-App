import 'package:equatable/equatable.dart';

/// Domain entity representing a hospital shift request received by a doctor.
class ShiftRequestEntity extends Equatable {
  final String id;
  final String requirementId;
  final String hospitalName;
  final String requirementDate;
  final String startTime;
  final String endTime;
  final String compensation;
  final String urgency;
  final String status;
  final String requestedAt;

  const ShiftRequestEntity({
    required this.id,
    required this.requirementId,
    required this.hospitalName,
    required this.requirementDate,
    required this.startTime,
    required this.endTime,
    required this.compensation,
    required this.urgency,
    required this.status,
    required this.requestedAt,
  });

  /// True ONLY when the hospital has confirmed the shift.
  bool get isConfirmed => status == 'CONFIRMED_BY_HOSPITAL';

  /// True when doctor accepted but awaiting hospital final confirmation.
  bool get isAwaitingConfirmation => status == 'ACCEPTED_BY_DOCTOR';

  @override
  List<Object?> get props => [
    id,
    requirementId,
    hospitalName,
    requirementDate,
    startTime,
    endTime,
    compensation,
    urgency,
    status,
    requestedAt,
  ];
}
