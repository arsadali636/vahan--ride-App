import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/job_application.dart';

enum ApplicationsStatus { initial, loading, loaded, failure }

class ApplicationsState extends Equatable {
  final ApplicationsStatus status;
  final List<JobApplication> applications;
  final String currentFilter;
  final int totalCount;
  final int page;
  final bool hasNext;
  final Failure? failure;

  const ApplicationsState({
    this.status = ApplicationsStatus.initial,
    this.applications = const [],
    this.currentFilter = 'ALL',
    this.totalCount = 0,
    this.page = 1,
    this.hasNext = false,
    this.failure,
  });

  bool get isLoading => status == ApplicationsStatus.loading;

  List<JobApplication> get filteredApplications {
    switch (currentFilter.toUpperCase()) {
      case 'ACTIVE':
        return applications.where((a) => a.isActive).toList();
      case 'OFFERS':
        return applications
            .where((a) => a.status.toUpperCase() == 'OFFER')
            .toList();
      case 'INTERVIEW':
        return applications
            .where((a) => a.status.toUpperCase() == 'INTERVIEW')
            .toList();
      case 'CLOSED':
        return applications.where((a) => a.isClosed).toList();
      case 'ALL':
      default:
        return applications;
    }
  }

  int get activeCount => applications.where((a) => a.isActive).length;
  int get offerCount =>
      applications.where((a) => a.status.toUpperCase() == 'OFFER').length;

  ApplicationsState copyWith({
    ApplicationsStatus? status,
    List<JobApplication>? applications,
    String? currentFilter,
    int? totalCount,
    int? page,
    bool? hasNext,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ApplicationsState(
      status: status ?? this.status,
      applications: applications ?? this.applications,
      currentFilter: currentFilter ?? this.currentFilter,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      hasNext: hasNext ?? this.hasNext,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    applications,
    currentFilter,
    totalCount,
    page,
    hasNext,
    failure,
  ];
}
