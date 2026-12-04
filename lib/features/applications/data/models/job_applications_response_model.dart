import 'package:equatable/equatable.dart';

import '../../domain/entities/job_applications_page.dart';
import 'job_application_model.dart';

/// Wire model for `MyApplicationsResponse`.
class JobApplicationsResponseModel extends Equatable {
  final int total;
  final int page;
  final List<JobApplicationModel> results;

  const JobApplicationsResponseModel({
    required this.total,
    required this.page,
    required this.results,
  });

  factory JobApplicationsResponseModel.fromJson(Map<String, dynamic> json) {
    return JobApplicationsResponseModel(
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      results: (json['results'] as List? ?? const [])
          .map(
            (e) => JobApplicationModel.fromJson(
              (e as Map).cast<String, dynamic>(),
            ),
          )
          .toList(),
    );
  }

  JobApplicationsPage toEntity() {
    return JobApplicationsPage(
      total: total,
      page: page,
      results: results.map((r) => r.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props => [total, page, results];
}
