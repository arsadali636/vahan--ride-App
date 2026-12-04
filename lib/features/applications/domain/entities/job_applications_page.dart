import 'package:equatable/equatable.dart';

import 'job_application.dart';

/// Paginated page of doctor's job applications.
class JobApplicationsPage extends Equatable {
  final int total;
  final int page;
  final List<JobApplication> results;

  const JobApplicationsPage({
    required this.total,
    required this.page,
    required this.results,
  });

  @override
  List<Object?> get props => [total, page, results];
}
