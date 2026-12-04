import 'package:equatable/equatable.dart';

import '../../domain/entities/shift_request.dart';

/// Wire model for `ShiftRequestOut`.
class ShiftRequestModel extends Equatable {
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

  const ShiftRequestModel({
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

  factory ShiftRequestModel.fromJson(Map<String, dynamic> json) {
    return ShiftRequestModel(
      id: json['id'] as String? ?? '',
      requirementId: json['requirement_id'] as String? ?? '',
      hospitalName: json['hospital_name'] as String? ?? '',
      requirementDate: json['requirement_date'] as String? ?? '',
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      compensation: json['compensation']?.toString() ?? '',
      urgency: json['urgency'] as String? ?? 'NORMAL',
      status: json['status'] as String? ?? 'REQUESTED',
      requestedAt: json['requested_at'] as String? ?? '',
    );
  }

  ShiftRequestEntity toEntity() {
    return ShiftRequestEntity(
      id: id,
      requirementId: requirementId,
      hospitalName: hospitalName,
      requirementDate: requirementDate,
      startTime: startTime,
      endTime: endTime,
      compensation: compensation,
      urgency: urgency,
      status: status,
      requestedAt: requestedAt,
    );
  }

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
