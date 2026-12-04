import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/jobs_repository.dart';
import 'jobs_event.dart';
import 'jobs_state.dart';

class JobsBloc extends Bloc<JobsEvent, JobsState> {
  final JobsRepository repository;

  Timer? _searchDebounce;

  JobsBloc({required this.repository}) : super(const JobsState()) {
    on<JobsLoadRequested>(_onLoadRequested);
    on<JobsCategoryChanged>(_onCategoryChanged);
    on<JobsSearchChanged>(_onSearchChanged);
    on<JobsFilterApplied>(_onFilterApplied);
    on<JobsFilterCleared>(_onFilterCleared);
    on<JobSaveToggled>(_onSaveToggled);
    on<JobApplyRequested>(_onApplyRequested);
  }

  Future<void> _onLoadRequested(
    JobsLoadRequested event,
    Emitter<JobsState> emit,
  ) async {
    emit(state.copyWith(status: JobsStatus.loading, clearError: true));
    await _fetchJobs(emit);
  }

  Future<void> _onCategoryChanged(
    JobsCategoryChanged event,
    Emitter<JobsState> emit,
  ) async {
    emit(
      state.copyWith(
        activeCategory: event.category,
        status: JobsStatus.loading,
        clearError: true,
      ),
    );
    await _fetchJobs(emit);
  }

  Future<void> _onSearchChanged(
    JobsSearchChanged event,
    Emitter<JobsState> emit,
  ) async {
    _searchDebounce?.cancel();
    emit(state.copyWith(searchQuery: event.query));
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      add(const JobsLoadRequested());
    });
  }

  Future<void> _onFilterApplied(
    JobsFilterApplied event,
    Emitter<JobsState> emit,
  ) async {
    emit(
      state.copyWith(
        filterJobType: event.jobType,
        filterCity: event.city,
        filterIsUrgent: event.isUrgent,
        status: JobsStatus.loading,
        clearError: true,
      ),
    );
    await _fetchJobs(emit);
  }

  Future<void> _onFilterCleared(
    JobsFilterCleared event,
    Emitter<JobsState> emit,
  ) async {
    emit(
      state.copyWith(
        clearFilterJobType: true,
        clearFilterCity: true,
        clearFilterIsUrgent: true,
        status: JobsStatus.loading,
        clearError: true,
      ),
    );
    await _fetchJobs(emit);
  }

  Future<void> _onSaveToggled(
    JobSaveToggled event,
    Emitter<JobsState> emit,
  ) async {
    final isSaved = state.savedJobIds.contains(event.jobId);
    final updated = Set<String>.from(state.savedJobIds);
    if (isSaved) {
      updated.remove(event.jobId);
      emit(state.copyWith(savedJobIds: updated, actionMessage: 'Job unsaved'));
      try {
        await repository.unsaveJob(event.jobId);
      } catch (_) {}
    } else {
      updated.add(event.jobId);
      emit(state.copyWith(savedJobIds: updated, actionMessage: 'Job saved!'));
      try {
        await repository.saveJob(event.jobId);
      } catch (_) {}
    }
  }

  Future<void> _onApplyRequested(
    JobApplyRequested event,
    Emitter<JobsState> emit,
  ) async {
    try {
      final success = await repository.applyToJob(
        event.jobId,
        cvFileId: event.cvFileId,
      );
      if (success) {
        final updatedApplied = Set<String>.from(state.appliedJobIds)
          ..add(event.jobId);
        emit(
          state.copyWith(
            appliedJobIds: updatedApplied,
            actionMessage: 'Application submitted successfully!',
          ),
        );
      }
    } on Failure catch (f) {
      if (f.message.toLowerCase().contains('already applied')) {
        final updatedApplied = Set<String>.from(state.appliedJobIds)
          ..add(event.jobId);
        emit(
          state.copyWith(
            appliedJobIds: updatedApplied,
            actionMessage: 'You have already applied for this job',
          ),
        );
      } else {
        emit(state.copyWith(actionMessage: f.message));
      }
    }
  }

  Future<void> _fetchJobs(Emitter<JobsState> emit) async {
    try {
      String? jobType = state.filterJobType;
      bool? isUrgent = state.filterIsUrgent;

      // Category overrides if specific tab is selected
      if (state.activeCategory == 'LOCUM_VISITING') {
        jobType = 'LOCUM';
      } else if (state.activeCategory == 'FULL_TIME') {
        jobType = 'FULL_TIME';
      } else if (state.activeCategory == 'PART_TIME') {
        jobType = 'PART_TIME';
      } else if (state.activeCategory == 'URGENT') {
        isUrgent = true;
      }

      final jobs = await repository.getJobs(
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
        jobType: jobType,
        city: state.filterCity,
        isUrgent: isUrgent,
      );

      // Also fetch saved jobs list once if empty
      Set<String> savedIds = state.savedJobIds;
      if (savedIds.isEmpty) {
        final list = await repository.getSavedJobIds();
        savedIds = list.toSet();
      }

      emit(
        state.copyWith(
          status: JobsStatus.loaded,
          jobs: jobs,
          savedJobIds: savedIds,
          clearError: true,
        ),
      );
    } on Failure catch (f) {
      emit(state.copyWith(status: JobsStatus.failure, error: f));
    }
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
