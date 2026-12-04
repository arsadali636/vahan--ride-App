import 'package:equatable/equatable.dart';

import '../../domain/entities/shift_requirement.dart';

class ShiftRequirementModel extends Equatable {
  final String id;
  final String hospitalId;
  final String specialtyId;
  final String requirementDate;
  final String startTime;
  final String endTime;
  final String city;
  final String state;
  final String compensation;
  final String currency;
  final int doctorsRequired;
  final String urgency;
  final String status;
  final String? notes;
  final String createdAt;

  const ShiftRequirementModel({
    required this.id,
    required this.hospitalId,
    required this.specialtyId,
    required this.requirementDate,
    required this.startTime,
    required this.endTime,
    this.city = '',
    this.state = '',
    required this.compensation,
    this.currency = 'INR',
    this.doctorsRequired = 1,
    this.urgency = 'NORMAL',
    this.status = 'OPEN',
    this.notes,
    required this.createdAt,
  });

  factory ShiftRequirementModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] as Map? ?? {};
    return ShiftRequirementModel(
      id: json['id'] as String? ?? '',
      hospitalId: json['hospital_id'] as String? ?? '',
      specialtyId: json['specialty_id'] as String? ?? '',
      requirementDate: json['requirement_date'] as String? ?? '',
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      city: loc['city'] as String? ?? '',
      state: loc['state'] as String? ?? '',
      compensation: json['compensation']?.toString() ?? '',
      currency: json['currency'] as String? ?? 'INR',
      doctorsRequired: json['doctors_required'] as int? ?? 1,
      urgency: json['urgency'] as String? ?? 'NORMAL',
      status: json['status'] as String? ?? 'OPEN',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'specialty_id': specialtyId,
      'qualification_ids': <String>[],
      'requirement_date': requirementDate,
      'start_time': startTime,
      'end_time': endTime,
      'location': {'city': city, 'state': state},
      'compensation': compensation,
      'currency': currency,
      'doctors_required': doctorsRequired,
      'urgency': urgency,
      if (notes != null) 'notes': notes,
    };
  }

  ShiftRequirement toEntity() {
    return ShiftRequirement(
      id: id,
      hospitalId: hospitalId,
      specialtyId: specialtyId,
      requirementDate: requirementDate,
      startTime: startTime,
      endTime: endTime,
      city: city,
      state: state,
      compensation: compensation,
      currency: currency,
      doctorsRequired: doctorsRequired,
      urgency: urgency,
      status: status,
      notes: notes,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    hospitalId,
    specialtyId,
    requirementDate,
    startTime,
    endTime,
    city,
    state,
    compensation,
    currency,
    doctorsRequired,
    urgency,
    status,
    notes,
    createdAt,
  ];
}

class ShiftRequirementsResponseModel extends Equatable {
  final int total;
  final int page;
  final List<ShiftRequirementModel> results;

  const ShiftRequirementsResponseModel({
    required this.total,
    required this.page,
    required this.results,
  });

  factory ShiftRequirementsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List? ?? const [];
    return ShiftRequirementsResponseModel(
      total: json['total'] as int? ?? rawResults.length,
      page: json['page'] as int? ?? 1,
      results: rawResults
          .map(
            (e) => ShiftRequirementModel.fromJson(
              (e as Map).cast<String, dynamic>(),
            ),
          )
          .toList(),
    );
  }

  @override
  List<Object?> get props => [total, page, results];
}
