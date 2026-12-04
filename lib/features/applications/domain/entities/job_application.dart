import 'package:equatable/equatable.dart';

/// Domain entity representing a doctor's job application.
class JobApplication extends Equatable {
  final String applicationId;
  final String jobId;
  final String jobTitle;
  final String hospitalName;
  final String status;
  final String appliedAt;

  const JobApplication({
    required this.applicationId,
    required this.jobId,
    required this.jobTitle,
    required this.hospitalName,
    required this.status,
    required this.appliedAt,
  });

  /// In-progress statuses per backend contract.
  bool get isActive =>
      status == 'APPLIED' ||
      status == 'SHORTLISTED' ||
      status == 'INTERVIEW' ||
      status == 'OFFER';

  bool get isClosed => status == 'REJECTED' || status == 'WITHDRAWN';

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
