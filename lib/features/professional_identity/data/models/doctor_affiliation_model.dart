import 'package:equatable/equatable.dart';

import '../../domain/entities/doctor_affiliation.dart';

/// Wire model for a hospital affiliation record.
///
/// Mirrors `AffiliationOut` / `AffiliationCreate` in OpenAPI.
class DoctorAffiliationModel extends Equatable {
  final String? id;
  final String hospitalName;
  final String role;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;

  const DoctorAffiliationModel({
    this.id,
    required this.hospitalName,
    required this.role,
    this.startDate,
    this.endDate,
    this.isCurrent = false,
  });

  factory DoctorAffiliationModel.fromJson(Map<String, dynamic> json) {
    return DoctorAffiliationModel(
      id: json['id'] as String?,
      hospitalName: json['hospital_name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      isCurrent: json['is_current'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hospital_name': hospitalName,
      'role': role,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      'is_current': isCurrent,
    };
  }

  DoctorAffiliation toEntity() {
    return DoctorAffiliation(
      id: id,
      hospitalName: hospitalName,
      role: role,
      startDate: startDate,
      endDate: endDate,
      isCurrent: isCurrent,
    );
  }

  factory DoctorAffiliationModel.fromEntity(DoctorAffiliation entity) {
    return DoctorAffiliationModel(
      id: entity.id,
      hospitalName: entity.hospitalName,
      role: entity.role,
      startDate: entity.startDate,
      endDate: entity.endDate,
      isCurrent: entity.isCurrent,
    );
  }

  @override
  List<Object?> get props => [
    id,
    hospitalName,
    role,
    startDate,
    endDate,
    isCurrent,
  ];
}
