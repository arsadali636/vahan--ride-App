import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/doctor_connection.dart';
import '../../domain/entities/doctor_search_result.dart';
import '../../domain/entities/public_doctor_profile.dart';

/// Search lifecycle of the doctor discovery screen.
enum DoctorNetworkStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  refreshing,
  empty,
  failure,
}

/// Lifecycle of the public doctor profile request.
enum DoctorNetworkProfileStatus { initial, loading, loaded, failure }

/// Active filter values for doctor discovery.
class DoctorNetworkFilters extends Equatable {
  final String? specialty;
  final String? city;
  final double? experienceMin;
  final bool? openToOpportunities;

  const DoctorNetworkFilters({
    this.specialty,
    this.city,
    this.experienceMin,
    this.openToOpportunities,
  });

  bool get isEmpty =>
      (specialty == null || specialty!.isEmpty) &&
      (city == null || city!.isEmpty) &&
      experienceMin == null &&
      openToOpportunities == null;

  DoctorNetworkFilters copyWith({
    String? specialty,
    String? city,
    double? experienceMin,
    bool? openToOpportunities,
  }) {
    return DoctorNetworkFilters(
      specialty: specialty ?? this.specialty,
      city: city ?? this.city,
      experienceMin: experienceMin ?? this.experienceMin,
      openToOpportunities: openToOpportunities ?? this.openToOpportunities,
    );
  }

  @override
  List<Object?> get props => [
    specialty,
    city,
    experienceMin,
    openToOpportunities,
  ];
}

/// Single source of truth for doctor discovery and connections.
class DoctorNetworkState extends Equatable {
  final DoctorNetworkStatus status;
  final String query;
  final DoctorNetworkFilters filters;
  final List<DoctorSearchResult> results;
  final int page;
  final int total;
  final bool hasReachedEnd;
  final Failure? error;

  final DoctorNetworkProfileStatus profileStatus;
  final PublicDoctorProfile? profile;
  final Failure? profileError;

  final Map<String, String> connectionStatuses;
  final List<DoctorConnection> connections;
  final bool isLoadingConnections;
  final String activeTab;
  final String? actionMessage;

  const DoctorNetworkState({
    this.status = DoctorNetworkStatus.initial,
    this.query = '',
    this.filters = const DoctorNetworkFilters(),
    this.results = const [],
    this.page = 1,
    this.total = 0,
    this.hasReachedEnd = false,
    this.error,
    this.profileStatus = DoctorNetworkProfileStatus.initial,
    this.profile,
    this.profileError,
    this.connectionStatuses = const {},
    this.connections = const [],
    this.isLoadingConnections = false,
    this.activeTab = 'all',
    this.actionMessage,
  });

  bool get isLoading => status == DoctorNetworkStatus.loading;
  bool get isLoadingMore => status == DoctorNetworkStatus.loadingMore;
  bool get isRefreshing => status == DoctorNetworkStatus.refreshing;

  DoctorNetworkState copyWith({
    DoctorNetworkStatus? status,
    String? query,
    DoctorNetworkFilters? filters,
    List<DoctorSearchResult>? results,
    int? page,
    int? total,
    bool? hasReachedEnd,
    Failure? error,
    bool clearError = false,
    DoctorNetworkProfileStatus? profileStatus,
    PublicDoctorProfile? profile,
    Failure? profileError,
    bool clearProfileError = false,
    Map<String, String>? connectionStatuses,
    List<DoctorConnection>? connections,
    bool? isLoadingConnections,
    String? activeTab,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return DoctorNetworkState(
      status: status ?? this.status,
      query: query ?? this.query,
      filters: filters ?? this.filters,
      results: results ?? this.results,
      page: page ?? this.page,
      total: total ?? this.total,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      error: clearError ? null : (error ?? this.error),
      profileStatus: profileStatus ?? this.profileStatus,
      profile: profile ?? this.profile,
      profileError: clearProfileError
          ? null
          : (profileError ?? this.profileError),
      connectionStatuses: connectionStatuses ?? this.connectionStatuses,
      connections: connections ?? this.connections,
      isLoadingConnections: isLoadingConnections ?? this.isLoadingConnections,
      activeTab: activeTab ?? this.activeTab,
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    query,
    filters,
    results,
    page,
    total,
    hasReachedEnd,
    error,
    profileStatus,
    profile,
    profileError,
    connectionStatuses,
    connections,
    isLoadingConnections,
    activeTab,
    actionMessage,
  ];
}
