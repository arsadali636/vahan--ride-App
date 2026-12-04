import 'package:equatable/equatable.dart';

import '../../domain/entities/job_application.dart';

/// Wire model for `ApplicationItem`.
class JobApplicationModel extends Equatable {
  final String applicationId;
  final String jobId;
  final String jobTitle;
  final String hospitalName;
  final String status;
  final String appliedAt;

  const JobApplicationModel({
    required this.applicationId,
    required this.jobId,
    required this.jobTitle,
    required this.hospitalName,
    required this.status,
    required this.appliedAt,
  });

  factory JobApplicationModel.fromJson(Map<String, dynamic> json) {
    return JobApplicationModel(
      applicationId: json['application_id'] as String? ?? '',
      jobId: json['job_id'] as String? ?? '',
      jobTitle: json['job_title'] as String? ?? '',
      hospitalName: json['hospital_name'] as String? ?? '',
      status: json['status'] as String? ?? 'APPLIED',
      appliedAt: json['applied_at'] as String? ?? '',
    );
  }

  JobApplication toEntity() {
    return JobApplication(
      applicationId: applicationId,
      jobId: jobId,
      jobTitle: jobTitle,
      hospitalName: hospitalName,
      status: status,
      appliedAt: appliedAt,
    );
  }

  @override
  List<Object?> get props => [
    applicationId,
    jobId,
    jobTitle,
    hospitalName,
    status,
    appliedAt,
  ];
}
