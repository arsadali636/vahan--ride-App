import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/doctor_search_query.dart';
import '../../domain/entities/doctor_search_result.dart';
import '../../domain/entities/paginated_result.dart';
import '../../domain/repositories/doctor_network_repository.dart';
import '../../domain/usecases/get_public_doctor_profile.dart';
import '../../domain/usecases/search_doctors.dart';
import 'doctor_network_event.dart';
import 'doctor_network_state.dart';

class DoctorNetworkBloc extends Bloc<DoctorNetworkEvent, DoctorNetworkState> {
  DoctorNetworkBloc({
    required SearchDoctors searchDoctors,
    required GetPublicDoctorProfile getDoctorProfile,
    DoctorNetworkRepository? repository,
  }) : _searchDoctors = searchDoctors,
       _getDoctorProfile = getDoctorProfile,
       _repository = repository,
       super(const DoctorNetworkState()) {
    on<DoctorSearchStarted>(_onSearchStarted);
    on<DoctorSearchQueryChanged>(_onSearchQueryChanged);
    on<DoctorSearchFiltersChanged>(_onSearchFiltersChanged);
    on<DoctorSearchLoadMoreRequested>(_onLoadMoreRequested);
    on<DoctorSearchRefreshRequested>(_onRefreshRequested);
    on<DoctorSearchCleared>(_onCleared);
    on<DoctorProfileRequested>(_onProfileRequested);
    on<DoctorConnectionRequested>(_onConnectionRequested);
    on<DoctorConnectionsLoadRequested>(_onConnectionsLoadRequested);
    on<DoctorConnectionAcceptRequested>(_onConnectionAcceptRequested);
    on<DoctorConnectionRejectRequested>(_onConnectionRejectRequested);
    on<DoctorConnectionRemoveRequested>(_onConnectionRemoveRequested);
  }

  static const int _pageSize = 20;
  static const Duration _debounceDuration = Duration(milliseconds: 400);

  final SearchDoctors _searchDoctors;
  final GetPublicDoctorProfile _getDoctorProfile;
  final DoctorNetworkRepository? _repository;

  Timer? _debounce;

  Future<void> _onSearchQueryChanged(
    DoctorSearchQueryChanged event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    _debounce?.cancel();
    final previousQuery = state.query;
    emit(state.copyWith(query: event.query));
    if (event.query.trim() == previousQuery.trim()) {
      return;
    }
    _debounce = Timer(_debounceDuration, () {
      add(const DoctorSearchStarted());
    });
  }

  Future<void> _onSearchStarted(
    DoctorSearchStarted event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    _debounce?.cancel();
    await _performSearch(emit, page: 1);
  }

  Future<void> _onSearchFiltersChanged(
    DoctorSearchFiltersChanged event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    _debounce?.cancel();
    emit(state.copyWith(filters: event.filters));
    await _performSearch(emit, page: 1);
  }

  Future<void> _onLoadMoreRequested(
    DoctorSearchLoadMoreRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    if (state.hasReachedEnd ||
        state.isLoadingMore ||
        state.isLoading ||
        state.isRefreshing ||
        state.status == DoctorNetworkStatus.initial) {
      return;
    }
    emit(state.copyWith(status: DoctorNetworkStatus.loadingMore));
    await _performSearch(emit, page: state.page + 1, isLoadMore: true);
  }

  Future<void> _onRefreshRequested(
    DoctorSearchRefreshRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    _debounce?.cancel();
    emit(state.copyWith(status: DoctorNetworkStatus.refreshing));
    await _performSearch(emit, page: 1);
    if (_repository != null) {
      add(const DoctorConnectionsLoadRequested(type: 'accepted'));
    }
  }

  void _onCleared(DoctorSearchCleared event, Emitter<DoctorNetworkState> emit) {
    _debounce?.cancel();
    emit(
      state.copyWith(
        status: DoctorNetworkStatus.initial,
        query: '',
        filters: const DoctorNetworkFilters(),
        results: const [],
        page: 1,
        total: 0,
        hasReachedEnd: false,
        clearError: true,
      ),
    );
  }

  Future<void> _onProfileRequested(
    DoctorProfileRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    emit(
      state.copyWith(
        profileStatus: DoctorNetworkProfileStatus.loading,
        clearProfileError: true,
      ),
    );
    try {
      final profile = await _getDoctorProfile(event.doctorId);
      emit(
        state.copyWith(
          profileStatus: DoctorNetworkProfileStatus.loaded,
          profile: profile,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          profileStatus: DoctorNetworkProfileStatus.failure,
          profileError: failure,
        ),
      );
    }
  }

  Future<void> _onConnectionRequested(
    DoctorConnectionRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    try {
      final connection = await repo.sendConnectionRequest(event.doctorId);
      final updatedStatuses = Map<String, String>.from(
        state.connectionStatuses,
      );
      updatedStatuses[event.doctorId] = connection.status;
      emit(
        state.copyWith(
          connectionStatuses: updatedStatuses,
          actionMessage: 'Connection request sent successfully',
        ),
      );
    } on Failure catch (f) {
      // If already connected/requested, update status to pending/connected
      final updatedStatuses = Map<String, String>.from(
        state.connectionStatuses,
      );
      if (f.message.toLowerCase().contains('already sent') ||
          f.message.toLowerCase().contains('already')) {
        updatedStatuses[event.doctorId] = 'PENDING';
      }
      emit(
        state.copyWith(
          connectionStatuses: updatedStatuses,
          actionMessage: f.message,
        ),
      );
    }
  }

  Future<void> _onConnectionsLoadRequested(
    DoctorConnectionsLoadRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    emit(state.copyWith(isLoadingConnections: true, activeTab: event.type));
    try {
      final connections = await repo.listConnections(type: event.type);
      final updatedStatuses = Map<String, String>.from(
        state.connectionStatuses,
      );
      for (final c in connections) {
        updatedStatuses[c.receiverId] = c.status;
        updatedStatuses[c.senderId] = c.status;
      }
      emit(
        state.copyWith(
          connections: connections,
          connectionStatuses: updatedStatuses,
          isLoadingConnections: false,
        ),
      );
    } on Failure {
      emit(state.copyWith(isLoadingConnections: false));
    }
  }

  Future<void> _onConnectionAcceptRequested(
    DoctorConnectionAcceptRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    try {
      await repo.acceptConnection(event.connectionId);
      add(const DoctorConnectionsLoadRequested(type: 'accepted'));
      emit(state.copyWith(actionMessage: 'Connection accepted'));
    } on Failure catch (f) {
      emit(state.copyWith(actionMessage: f.message));
    }
  }

  Future<void> _onConnectionRejectRequested(
    DoctorConnectionRejectRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    try {
      await repo.rejectConnection(event.connectionId);
      add(const DoctorConnectionsLoadRequested(type: 'received'));
      emit(state.copyWith(actionMessage: 'Connection request declined'));
    } on Failure catch (f) {
      emit(state.copyWith(actionMessage: f.message));
    }
  }

  Future<void> _onConnectionRemoveRequested(
    DoctorConnectionRemoveRequested event,
    Emitter<DoctorNetworkState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    try {
      await repo.removeConnection(event.connectionId);
      add(const DoctorConnectionsLoadRequested(type: 'accepted'));
      emit(state.copyWith(actionMessage: 'Connection removed'));
    } on Failure catch (f) {
      emit(state.copyWith(actionMessage: f.message));
    }
  }

  Future<void> _performSearch(
    Emitter<DoctorNetworkState> emit, {
    required int page,
    bool isLoadMore = false,
  }) async {
    final query = DoctorSearchQuery(
      search: state.query.isEmpty ? null : state.query,
      specialty: state.filters.specialty,
      city: state.filters.city,
      experienceMin: state.filters.experienceMin,
      openToOpportunities: state.filters.openToOpportunities,
      page: page,
      pageSize: _pageSize,
    );

    if (!isLoadMore) {
      emit(
        state.copyWith(status: DoctorNetworkStatus.loading, clearError: true),
      );
    }

    try {
      final PaginatedResult<DoctorSearchResult> paginated =
          await _searchDoctors(query);

      final combined = isLoadMore
          ? <DoctorSearchResult>[...state.results, ...paginated.items]
          : paginated.items;

      final hasReachedEnd =
          combined.length >= paginated.total ||
          paginated.items.length < _pageSize;

      final status = combined.isEmpty
          ? DoctorNetworkStatus.empty
          : DoctorNetworkStatus.loaded;

      emit(
        state.copyWith(
          status: status,
          results: combined,
          page: page,
          total: paginated.total,
          hasReachedEnd: hasReachedEnd,
          clearError: true,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: isLoadMore
              ? DoctorNetworkStatus.loaded
              : DoctorNetworkStatus.failure,
          error: failure,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
