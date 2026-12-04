import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:doc_connect_app/features/availability/domain/entities/shift_requirement.dart';
import 'package:doc_connect_app/features/hospital/data/models/hospital_model.dart';
import 'package:doc_connect_app/features/hospital/domain/repositories/hospital_repository.dart';

abstract class HospitalEvent extends Equatable {
  const HospitalEvent();
  @override
  List<Object?> get props => [];
}

class HospitalDashboardLoadRequested extends HospitalEvent {
  const HospitalDashboardLoadRequested();
}

class HospitalProfileRefreshRequested extends HospitalEvent {
  const HospitalProfileRefreshRequested();
}

enum HospitalStatus { initial, loading, loaded, failure }

class HospitalState extends Equatable {
  final HospitalStatus status;
  final HospitalModel? profile;
  final List<HospitalCandidateModel> candidates;
  final List<ShiftRequirement> myShifts;
  final String? errorMessage;

  const HospitalState({
    this.status = HospitalStatus.initial,
    this.profile,
    this.candidates = const [],
    this.myShifts = const [],
    this.errorMessage,
  });

  HospitalState copyWith({
    HospitalStatus? status,
    HospitalModel? profile,
    List<HospitalCandidateModel>? candidates,
    List<ShiftRequirement>? myShifts,
    String? errorMessage,
  }) {
    return HospitalState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      candidates: candidates ?? this.candidates,
      myShifts: myShifts ?? this.myShifts,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    profile,
    candidates,
    myShifts,
    errorMessage,
  ];
}

class HospitalBloc extends Bloc<HospitalEvent, HospitalState> {
  final HospitalRepository repository;

  HospitalBloc({required this.repository}) : super(const HospitalState()) {
    on<HospitalDashboardLoadRequested>(_onDashboardLoad);
    on<HospitalProfileRefreshRequested>(_onRefresh);
  }

  Future<void> _onDashboardLoad(
    HospitalDashboardLoadRequested event,
    Emitter<HospitalState> emit,
  ) async {
    emit(state.copyWith(status: HospitalStatus.loading));
    try {
      final profile = await repository.getHospitalProfile();
      final candidates = await repository.getCandidates();
      final myShifts = await repository.getMyShiftRequirements();
      emit(
        state.copyWith(
          status: HospitalStatus.loaded,
          profile: profile,
          candidates: candidates,
          myShifts: myShifts,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HospitalStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onRefresh(
    HospitalProfileRefreshRequested event,
    Emitter<HospitalState> emit,
  ) async {
    try {
      final profile = await repository.getHospitalProfile();
      final candidates = await repository.getCandidates();
      final myShifts = await repository.getMyShiftRequirements();
      emit(
        state.copyWith(
          status: HospitalStatus.loaded,
          profile: profile,
          candidates: candidates,
          myShifts: myShifts,
        ),
      );
    } catch (_) {}
  }
}
