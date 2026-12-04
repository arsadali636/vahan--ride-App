import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/repositories/applications_repository.dart';
import 'applications_event.dart';
import 'applications_state.dart';

class ApplicationsBloc extends Bloc<ApplicationsEvent, ApplicationsState> {
  final ApplicationsRepository repository;

  ApplicationsBloc({required this.repository})
    : super(const ApplicationsState()) {
    on<ApplicationsLoadRequested>(_onLoadRequested);
    on<ApplicationsFilterChanged>(_onFilterChanged);
  }

  Future<void> _onLoadRequested(
    ApplicationsLoadRequested event,
    Emitter<ApplicationsState> emit,
  ) async {
    emit(
      state.copyWith(status: ApplicationsStatus.loading, clearFailure: true),
    );
    try {
      final pageData = await repository.getMyApplications(page: event.page);
      emit(
        state.copyWith(
          status: ApplicationsStatus.loaded,
          applications: pageData.results,
          totalCount: pageData.total,
          page: pageData.page,
          currentFilter: event.filter ?? state.currentFilter,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(status: ApplicationsStatus.failure, failure: e));
    } catch (e) {
      emit(
        state.copyWith(
          status: ApplicationsStatus.failure,
          failure: UnexpectedFailure(e.toString()),
        ),
      );
    }
  }

  void _onFilterChanged(
    ApplicationsFilterChanged event,
    Emitter<ApplicationsState> emit,
  ) {
    emit(state.copyWith(currentFilter: event.filter));
  }
}
