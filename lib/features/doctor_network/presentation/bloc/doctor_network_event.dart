import 'package:equatable/equatable.dart';

import 'doctor_network_state.dart';

sealed class DoctorNetworkEvent extends Equatable {
  const DoctorNetworkEvent();

  @override
  List<Object?> get props => [];
}

/// Kick off the first search (page 1) with the current query/filters.
class DoctorSearchStarted extends DoctorNetworkEvent {
  const DoctorSearchStarted();
}

/// The search text changed. Debounced by the bloc.
class DoctorSearchQueryChanged extends DoctorNetworkEvent {
  final String query;

  const DoctorSearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

/// Filter values changed. Always resets pagination and searches page 1.
class DoctorSearchFiltersChanged extends DoctorNetworkEvent {
  final DoctorNetworkFilters filters;

  const DoctorSearchFiltersChanged(this.filters);

  @override
  List<Object?> get props => [filters];
}

/// The user scrolled near the bottom — fetch the next page.
class DoctorSearchLoadMoreRequested extends DoctorNetworkEvent {
  const DoctorSearchLoadMoreRequested();
}

/// Pull-to-refresh: refetch page 1 and replace the results.
class DoctorSearchRefreshRequested extends DoctorNetworkEvent {
  const DoctorSearchRefreshRequested();
}

/// Clear the search and return to the discovery prompt.
class DoctorSearchCleared extends DoctorNetworkEvent {
  const DoctorSearchCleared();
}

/// Load a doctor's public profile for the detail screen.
class DoctorProfileRequested extends DoctorNetworkEvent {
  final String doctorId;

  const DoctorProfileRequested(this.doctorId);

  @override
  List<Object?> get props => [doctorId];
}

/// Send a connection request to another doctor.
class DoctorConnectionRequested extends DoctorNetworkEvent {
  final String doctorId;

  const DoctorConnectionRequested(this.doctorId);

  @override
  List<Object?> get props => [doctorId];
}

/// Load connections list (e.g. 'accepted', 'received', 'sent').
class DoctorConnectionsLoadRequested extends DoctorNetworkEvent {
  final String type;

  const DoctorConnectionsLoadRequested({this.type = 'accepted'});

  @override
  List<Object?> get props => [type];
}

/// Accept an incoming connection request.
class DoctorConnectionAcceptRequested extends DoctorNetworkEvent {
  final String connectionId;

  const DoctorConnectionAcceptRequested(this.connectionId);

  @override
  List<Object?> get props => [connectionId];
}

/// Reject an incoming connection request.
class DoctorConnectionRejectRequested extends DoctorNetworkEvent {
  final String connectionId;

  const DoctorConnectionRejectRequested(this.connectionId);

  @override
  List<Object?> get props => [connectionId];
}

/// Remove a connection.
class DoctorConnectionRemoveRequested extends DoctorNetworkEvent {
  final String connectionId;

  const DoctorConnectionRemoveRequested(this.connectionId);

  @override
  List<Object?> get props => [connectionId];
}
