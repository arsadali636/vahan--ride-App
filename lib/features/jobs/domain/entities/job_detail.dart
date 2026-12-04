import 'package:equatable/equatable.dart';

/// Detailed view of a job posting.
class JobDetail extends Equatable {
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

  const JobDetail({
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

  String get locationLabel {
    if (city.isNotEmpty && state.isNotEmpty) return '$city, $state';
    if (city.isNotEmpty) return city;
    if (state.isNotEmpty) return state;
    return '';
  }

  String get salaryLabel {
    if (salaryMin == null && salaryMax == null) return 'Competitive';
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
