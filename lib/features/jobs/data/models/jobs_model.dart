import 'package:equatable/equatable.dart';

import '../../domain/entities/job_detail.dart';
import '../../domain/entities/job_item.dart';

class JobItemModel extends Equatable {
  final String id;
  final String title;
  final String hospitalName;
  final String jobType;
  final String city;
  final String state;
  final bool isUrgent;
  final String? salaryMin;
  final String? salaryMax;
  final String salaryVisibility;
  final String? publishedAt;
  final int? matchScore;
  final List<String> matchFactors;

  const JobItemModel({
    required this.id,
    required this.title,
    required this.hospitalName,
    required this.jobType,
    this.city = '',
    this.state = '',
    this.isUrgent = false,
    this.salaryMin,
    this.salaryMax,
    this.salaryVisibility = 'PUBLIC',
    this.publishedAt,
    this.matchScore,
    this.matchFactors = const [],
  });

  factory JobItemModel.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map? ?? {};
    return JobItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      hospitalName: json['hospital_name'] as String? ?? '',
      jobType: json['job_type'] as String? ?? 'FULL_TIME',
      city: location['city'] as String? ?? '',
      state: location['state'] as String? ?? '',
      isUrgent: json['is_urgent'] as bool? ?? false,
      salaryMin: json['salary_min']?.toString(),
      salaryMax: json['salary_max']?.toString(),
      salaryVisibility: json['salary_visibility'] as String? ?? 'PUBLIC',
      publishedAt: json['published_at'] as String?,
      matchScore: json['match_score'] as int?,
      matchFactors: (json['match_factors'] as List? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  JobItem toEntity() {
    return JobItem(
      id: id,
      title: title,
      hospitalName: hospitalName,
      jobType: jobType,
      city: city,
      state: state,
      isUrgent: isUrgent,
      salaryMin: salaryMin,
      salaryMax: salaryMax,
      salaryVisibility: salaryVisibility,
      publishedAt: publishedAt,
      matchScore: matchScore,
      matchFactors: matchFactors,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    hospitalName,
    jobType,
    city,
    state,
    isUrgent,
    salaryMin,
    salaryMax,
    salaryVisibility,
    publishedAt,
    matchScore,
    matchFactors,
  ];
}

class JobListResponseModel extends Equatable {
  final int total;
  final int page;
  final int pageSize;
  final List<JobItemModel> results;

  const JobListResponseModel({
    required this.total,
    required this.page,
    required this.pageSize,
    required this.results,
  });

  factory JobListResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List? ?? const [];
    return JobListResponseModel(
      total: json['total'] as int? ?? rawResults.length,
      page: json['page'] as int? ?? 1,
      pageSize: json['page_size'] as int? ?? 20,
      results: rawResults
          .map((e) => JobItemModel.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [total, page, pageSize, results];
}

class JobDetailModel extends Equatable {
  final String id;
  final String title;
  final String hospitalId;
  final String hospitalName;
  final String description;
  final String? responsibilities;
  final String? requirements;
  final String city;
  final String state;
  final String jobType;
  final String shiftType;
  final double experienceMinYears;
  final double? experienceMaxYears;
  final String? salaryMin;
  final String? salaryMax;
  final String salaryVisibility;
  final int positions;
  final bool isUrgent;
  final String? closingDate;

  const JobDetailModel({
    required this.id,
    required this.title,
    required this.hospitalId,
    required this.hospitalName,
    required this.description,
    this.responsibilities,
    this.requirements,
    this.city = '',
    this.state = '',
    required this.jobType,
    required this.shiftType,
    this.experienceMinYears = 0,
    this.experienceMaxYears,
    this.salaryMin,
    this.salaryMax,
    this.salaryVisibility = 'PUBLIC',
    this.positions = 1,
    this.isUrgent = false,
    this.closingDate,
  });

  factory JobDetailModel.fromJson(Map<String, dynamic> json) {
    final loc = json['location'] as Map? ?? {};
    return JobDetailModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      hospitalId: json['hospital_id'] as String? ?? '',
      hospitalName: json['hospital_name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      responsibilities: json['responsibilities'] as String?,
      requirements: json['requirements'] as String?,
      city: loc['city'] as String? ?? '',
      state: loc['state'] as String? ?? '',
      jobType: json['job_type'] as String? ?? 'FULL_TIME',
      shiftType: json['shift_type'] as String? ?? 'DAY',
      experienceMinYears:
          (json['experience_min_years'] as num?)?.toDouble() ?? 0,
      experienceMaxYears: (json['experience_max_years'] as num?)?.toDouble(),
      salaryMin: json['salary_min']?.toString(),
      salaryMax: json['salary_max']?.toString(),
      salaryVisibility: json['salary_visibility'] as String? ?? 'PUBLIC',
      positions: json['positions'] as int? ?? 1,
      isUrgent: json['is_urgent'] as bool? ?? false,
      closingDate: json['closing_date'] as String?,
    );
  }

  JobDetail toEntity() {
    return JobDetail(
      id: id,
      title: title,
      hospitalId: hospitalId,
      hospitalName: hospitalName,
      description: description,
      responsibilities: responsibilities,
      requirements: requirements,
      city: city,
      state: state,
      jobType: jobType,
      shiftType: shiftType,
      experienceMinYears: experienceMinYears,
      experienceMaxYears: experienceMaxYears,
      salaryMin: salaryMin,
      salaryMax: salaryMax,
      salaryVisibility: salaryVisibility,
      positions: positions,
      isUrgent: isUrgent,
      closingDate: closingDate,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    hospitalId,
    hospitalName,
    description,
    responsibilities,
    requirements,
    city,
    state,
    jobType,
    shiftType,
    experienceMinYears,
    experienceMaxYears,
    salaryMin,
    salaryMax,
    salaryVisibility,
    positions,
    isUrgent,
    closingDate,
  ];
}
