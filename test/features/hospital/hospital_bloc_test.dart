import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/features/availability/domain/entities/shift_requirement.dart';
import 'package:doc_connect_app/features/hospital/data/models/hospital_model.dart';
import 'package:doc_connect_app/features/hospital/domain/repositories/hospital_repository.dart';
import 'package:doc_connect_app/features/hospital/presentation/bloc/hospital_bloc.dart';

class FakeHospitalRepository implements HospitalRepository {
  HospitalModel? hospitalProfile;
  List<HospitalCandidateModel> candidates = [];
  List<ShiftRequirement> myShifts = [];
  bool shouldThrow = false;

  @override
  Future<HospitalModel> getHospitalProfile() async {
    if (shouldThrow) throw Exception('Network error');
    return hospitalProfile!;
  }

  @override
  Future<List<HospitalCandidateModel>> getCandidates({int page = 1}) async {
    if (shouldThrow) throw Exception('Network error');
    return candidates;
  }

  @override
  Future<List<ShiftRequirement>> getMyShiftRequirements() async {
    if (shouldThrow) throw Exception('Network error');
    return myShifts;
  }
}

void main() {
  late FakeHospitalRepository fakeRepository;
  late HospitalBloc hospitalBloc;

  const testHospital = HospitalModel(
    id: 'hosp-1',
    name: 'Apollo Hospital',
    type: 'HOSPITAL',
    city: 'New Delhi',
    bedCount: 500,
    verificationStatus: 'VERIFIED',
  );

  const testCandidates = [
    HospitalCandidateModel(
      id: 'doc-1',
      fullName: 'Dr. Arjun Sharma',
      experienceYears: 7,
      verificationStatus: 'VERIFIED',
    ),
  ];

  const testShifts = [
    ShiftRequirement(
      id: 'req-1',
      hospitalId: 'hosp-1',
      specialtyId: 'spec-1',
      requirementDate: '2026-12-01',
      startTime: '20:00',
      endTime: '08:00',
      doctorsRequired: 2,
      compensation: '6500',
      urgency: 'HIGH',
      status: 'OPEN',
      notes: 'ICU experience mandatory',
      createdAt: '2026-11-20',
    ),
  ];

  setUp(() {
    fakeRepository = FakeHospitalRepository();
    hospitalBloc = HospitalBloc(repository: fakeRepository);
  });

  tearDown(() {
    hospitalBloc.close();
  });

  test('initial state has initial status and empty data', () {
    expect(hospitalBloc.state.status, equals(HospitalStatus.initial));
    expect(hospitalBloc.state.profile, isNull);
    expect(hospitalBloc.state.candidates, isEmpty);
    expect(hospitalBloc.state.myShifts, isEmpty);
  });

  test('emits [loading, loaded] when HospitalDashboardLoadRequested succeeds', () async {
    fakeRepository.hospitalProfile = testHospital;
    fakeRepository.candidates = testCandidates;
    fakeRepository.myShifts = testShifts;

    final expectedStates = [
      const HospitalState(status: HospitalStatus.loading),
      const HospitalState(
        status: HospitalStatus.loaded,
        profile: testHospital,
        candidates: testCandidates,
        myShifts: testShifts,
      ),
    ];

    expectLater(hospitalBloc.stream, emitsInOrder(expectedStates));

    hospitalBloc.add(const HospitalDashboardLoadRequested());
  });

  test('emits [loading, failure] when HospitalDashboardLoadRequested fails', () async {
    fakeRepository.shouldThrow = true;

    expectLater(
      hospitalBloc.stream,
      emitsInOrder([
        const HospitalState(status: HospitalStatus.loading),
        predicate<HospitalState>((state) =>
            state.status == HospitalStatus.failure &&
            state.errorMessage != null &&
            state.errorMessage!.contains('Network error')),
      ]),
    );

    hospitalBloc.add(const HospitalDashboardLoadRequested());
  });
}
