import 'package:equatable/equatable.dart';

sealed class JobsEvent extends Equatable {
  const JobsEvent();

  @override
  List<Object?> get props => [];
}

class JobsLoadRequested extends JobsEvent {
  final bool refresh;

  const JobsLoadRequested({this.refresh = false});

  @override
  List<Object?> get props => [refresh];
}

class JobsCategoryChanged extends JobsEvent {
  /// 'ALL', 'LOCUM_VISITING', 'FULL_TIME', 'PART_TIME', 'URGENT'
  final String category;

  const JobsCategoryChanged(this.category);

  @override
  List<Object?> get props => [category];
}

class JobsSearchChanged extends JobsEvent {
  final String query;

  const JobsSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class JobsFilterApplied extends JobsEvent {
  final String? jobType;
  final String? city;
  final bool? isUrgent;

  const JobsFilterApplied({this.jobType, this.city, this.isUrgent});

  @override
  List<Object?> get props => [jobType, city, isUrgent];
}

class JobsFilterCleared extends JobsEvent {
  const JobsFilterCleared();
}

class JobSaveToggled extends JobsEvent {
  final String jobId;

  const JobSaveToggled(this.jobId);

  @override
  List<Object?> get props => [jobId];
}

class JobApplyRequested extends JobsEvent {
  final String jobId;
  final String? cvFileId;

  const JobApplyRequested(this.jobId, {this.cvFileId});

  @override
  List<Object?> get props => [jobId, cvFileId];
}
