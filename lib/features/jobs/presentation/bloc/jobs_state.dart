import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/job_item.dart';

enum JobsStatus { initial, loading, loaded, failure }

class JobsState extends Equatable {
  final JobsStatus status;
  final List<JobItem> jobs;
  final Set<String> savedJobIds;
  final Set<String> appliedJobIds;
  final String
  activeCategory; // 'ALL', 'LOCUM_VISITING', 'FULL_TIME', 'PART_TIME', 'URGENT'
  final String searchQuery;
  final String? filterJobType;
  final String? filterCity;
  final bool? filterIsUrgent;
  final Failure? error;
  final String? actionMessage;

  const JobsState({
    this.status = JobsStatus.initial,
    this.jobs = const [],
    this.savedJobIds = const {},
    this.appliedJobIds = const {},
    this.activeCategory = 'ALL',
    this.searchQuery = '',
    this.filterJobType,
    this.filterCity,
    this.filterIsUrgent,
    this.error,
    this.actionMessage,
  });

  bool get isLoading => status == JobsStatus.loading;

  int get activeFiltersCount {
    int count = 0;
    if (filterJobType != null &&
        filterJobType!.isNotEmpty &&
        filterJobType != 'ALL') {
      count++;
    }
    if (filterCity != null && filterCity!.isNotEmpty) {
      count++;
    }
    if (filterIsUrgent == true) {
      count++;
    }
    return count;
  }

  JobsState copyWith({
    JobsStatus? status,
    List<JobItem>? jobs,
    Set<String>? savedJobIds,
    Set<String>? appliedJobIds,
    String? activeCategory,
    String? searchQuery,
    String? filterJobType,
    bool clearFilterJobType = false,
    String? filterCity,
    bool clearFilterCity = false,
    bool? filterIsUrgent,
    bool clearFilterIsUrgent = false,
    Failure? error,
    bool clearError = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return JobsState(
      status: status ?? this.status,
      jobs: jobs ?? this.jobs,
      savedJobIds: savedJobIds ?? this.savedJobIds,
      appliedJobIds: appliedJobIds ?? this.appliedJobIds,
      activeCategory: activeCategory ?? this.activeCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      filterJobType: clearFilterJobType
          ? null
          : (filterJobType ?? this.filterJobType),
      filterCity: clearFilterCity ? null : (filterCity ?? this.filterCity),
      filterIsUrgent: clearFilterIsUrgent
          ? null
          : (filterIsUrgent ?? this.filterIsUrgent),
      error: clearError ? null : (error ?? this.error),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    jobs,
    savedJobIds,
    appliedJobIds,
    activeCategory,
    searchQuery,
    filterJobType,
    filterCity,
    filterIsUrgent,
    error,
    actionMessage,
  ];
}
