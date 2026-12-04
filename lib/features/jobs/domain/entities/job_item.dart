import 'package:equatable/equatable.dart';

/// One job listing item shown in the Jobs discovery feed.
class JobItem extends Equatable {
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

  const JobItem({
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

  String get locationLabel {
    if (city.isNotEmpty && state.isNotEmpty) return '$city, $state';
    if (city.isNotEmpty) return city;
    if (state.isNotEmpty) return state;
    return '';
  }

  String get salaryLabel {
    if (salaryMin == null && salaryMax == null) return '';
    if (salaryMin != null && salaryMax != null) {
      return '₹${salaryMin!} - ₹${salaryMax!}';
    }
    if (salaryMin != null) return 'From ₹${salaryMin!}';
    return 'Up to ₹${salaryMax!}';
  }

  String get jobTypeDisplay {
    switch (jobType.toUpperCase()) {
      case 'FULL_TIME':
        return 'Full Time';
      case 'PART_TIME':
        return 'Part Time';
      case 'LOCUM':
        return 'Locum';
      case 'VISITING':
        return 'Visiting';
      case 'CONTRACT':
        return 'Contract';
      default:
        return jobType;
    }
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
