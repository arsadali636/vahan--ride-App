import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/availability/domain/entities/availability_item.dart';
import 'package:doc_connect_app/features/availability/domain/entities/availability_preferences.dart';
import 'package:doc_connect_app/features/availability/domain/entities/availability_slot.dart';
import 'package:doc_connect_app/features/availability/domain/entities/shift_request.dart';
import 'package:doc_connect_app/features/availability/domain/entities/shift_requirement.dart';
import 'package:doc_connect_app/features/availability/domain/repositories/availability_repository.dart';
import 'package:doc_connect_app/features/availability/presentation/bloc/availability_bloc.dart';
import 'package:doc_connect_app/features/availability/presentation/bloc/availability_event.dart';
import 'package:doc_connect_app/features/availability/presentation/bloc/availability_state.dart';
import 'package:doc_connect_app/features/availability/presentation/pages/availability_page.dart';

class _FakeAvailabilityRepo implements AvailabilityRepository {
  List<AvailabilityItem> availabilities = [
    const AvailabilityItem(
      id: 'avail-1',
      availabilityType: 'LOCUM',
      availableFrom: '2026-11-01',
      availableUntil: '2026-11-15',
      isActive: true,
      minimumCompensation: '8000',
    ),
  ];

  AvailabilityPreferencesEntity preferences =
      const AvailabilityPreferencesEntity(
        preferredAvailabilityTypes: ['LOCUM'],
        preferredRadiusKm: 30,
        minimumCompensation: '8000',
        autoAccept: false,
      );

  List<ShiftRequestEntity> shiftRequests = [
    const ShiftRequestEntity(
      id: 'req-1',
      requirementId: 'req-post-1',
      hospitalName: 'Apollo Hospital',
      requirementDate: '2026-11-05',
      startTime: '09:00',
      endTime: '17:00',
      compensation: '₹8,500',
      urgency: 'HIGH',
      status: 'PENDING',
      requestedAt: '2026-11-02T10:00:00Z',
    ),
    const ShiftRequestEntity(
      id: 'req-2',
      requirementId: 'req-post-2',
      hospitalName: 'Fortis Healthcare',
      requirementDate: '2026-11-08',
      startTime: '10:00',
      endTime: '18:00',
      compensation: '₹9,000',
      urgency: 'NORMAL',
      status: 'ACCEPTED_BY_DOCTOR',
      requestedAt: '2026-11-01T10:00:00Z',
    ),
  ];

  @override
  Future<List<AvailabilityItem>> listMyAvailabilities({bool? isActive}) async =>
      availabilities;

  @override
  Future<AvailabilityItem> createAvailability({
    required String availabilityType,
    required String availableFrom,
    required String availableUntil,
    List<AvailabilitySlot> slots = const [],
    String? minimumCompensation,
    String currency = 'INR',
    String? notes,
  }) async {
    final newItem = AvailabilityItem(
      id: 'avail-new',
      availabilityType: availabilityType,
      availableFrom: availableFrom,
      availableUntil: availableUntil,
      isActive: true,
      minimumCompensation: minimumCompensation,
    );
    availabilities.add(newItem);
    return newItem;
  }

  @override
  Future<AvailabilityItem> updateAvailability({
    required String availabilityId,
    required Map<String, dynamic> update,
  }) async {
    return availabilities.firstWhere((a) => a.id == availabilityId);
  }

  @override
  Future<void> deleteAvailability(String availabilityId) async {
    availabilities.removeWhere((a) => a.id == availabilityId);
  }

  @override
  Future<List<AvailabilitySlot>> listSlots(String availabilityId) async =>
      const [];

  @override
  Future<AvailabilitySlot> addSlot({
    required String availabilityId,
    required String slotDate,
    required String startTime,
    required String endTime,
  }) async {
    return AvailabilitySlot(
      id: 'slot-new',
      slotDate: slotDate,
      startTime: startTime,
      endTime: endTime,
    );
  }

  @override
  Future<AvailabilitySlot> updateSlot({
    required String slotId,
    required String slotDate,
    required String startTime,
    required String endTime,
  }) async {
    return AvailabilitySlot(
      id: slotId,
      slotDate: slotDate,
      startTime: startTime,
      endTime: endTime,
    );
  }

  @override
  Future<void> deleteSlot(String slotId) async {}

  @override
  Future<AvailabilityPreferencesEntity> getPreferences() async => preferences;

  @override
  Future<AvailabilityPreferencesEntity> updatePreferences({
    List<String> preferredAvailabilityTypes = const [],
    int? preferredRadiusKm,
    String? minimumCompensation,
    String currency = 'INR',
    bool autoAccept = false,
  }) async {
    preferences = AvailabilityPreferencesEntity(
      preferredAvailabilityTypes: preferredAvailabilityTypes,
      preferredRadiusKm: preferredRadiusKm,
      minimumCompensation: minimumCompensation,
      autoAccept: autoAccept,
    );
    return preferences;
  }

  @override
  Future<List<ShiftRequestEntity>> listMyShiftRequests() async => shiftRequests;

  @override
  Future<Map<String, dynamic>> respondToShiftRequest({
    required String requestId,
    required bool accept,
  }) async {
    final index = shiftRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final req = shiftRequests[index];
      shiftRequests[index] = ShiftRequestEntity(
        id: req.id,
        requirementId: req.requirementId,
        hospitalName: req.hospitalName,
        requirementDate: req.requirementDate,
        startTime: req.startTime,
        endTime: req.endTime,
        compensation: req.compensation,
        urgency: req.urgency,
        status: accept ? 'ACCEPTED_BY_DOCTOR' : 'DECLINED_BY_DOCTOR',
        requestedAt: req.requestedAt,
      );
    }
    return {'status': 'ok'};
  }

  @override
  Future<List<ShiftRequirement>> listShiftRequirements({
    String? urgency,
    String? city,
    String? specialty,
    int page = 1,
    int pageSize = 20,
  }) async {
    return [
      const ShiftRequirement(
        id: 'shift-1',
        hospitalId: 'hosp-1',
        specialtyId: '8617da80-832c-4ee6-9b9d-2e689f67e2de',
        requirementDate: '2026-11-10',
        startTime: '09:00:00',
        endTime: '17:00:00',
        city: 'Mumbai',
        state: 'Maharashtra',
        compensation: '12000',
        doctorsRequired: 1,
        urgency: 'URGENT',
        createdAt: '2026-11-03T10:00:00Z',
      ),
    ];
  }

  @override
  Future<bool> requestShift(String requirementId) async => true;

  @override
  Future<ShiftRequirement> postShiftRequirement(
    ShiftRequirement requirement,
  ) async => requirement;

  @override
  Future<List<Map<String, dynamic>>> listAvailableDoctors({
    String? availabilityType,
    String? city,
  }) async {
    return [
      {
        'id': 'doc-1',
        'full_name': 'Dr. Test Doctor',
        'city': 'Mumbai',
        'state': 'Maharashtra',
      },
    ];
  }
}

class _FakeHospitalAvailabilityRepo extends _FakeAvailabilityRepo {
  @override
  Future<List<AvailabilityItem>> listMyAvailabilities({bool? isActive}) async {
    throw Exception('Not a doctor');
  }

  @override
  Future<AvailabilityPreferencesEntity> getPreferences() async {
    throw Exception('Not a doctor');
  }

  @override
  Future<List<ShiftRequestEntity>> listMyShiftRequests() async {
    throw Exception('Not a doctor');
  }
}

void main() {
  test(
    'AvailabilityBloc gracefully handles hospital accounts when doctor endpoints throw 403',
    () async {
      final repo = _FakeHospitalAvailabilityRepo();
      final bloc = AvailabilityBloc(repository: repo);

      bloc.add(const AvailabilityLoadRequested());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<AvailabilityState>(
            (s) => s.status == AvailabilityStatus.loading,
          ),
          predicate<AvailabilityState>(
            (s) =>
                s.status == AvailabilityStatus.loaded &&
                s.availabilities.isEmpty &&
                s.shiftRequests.isEmpty &&
                s.shiftRequirements.isNotEmpty &&
                s.availableDoctors.isNotEmpty,
          ),
        ]),
      );

      await bloc.close();
    },
  );
  test(
    'AvailabilityBloc loads availabilities, preferences and requests',
    () async {
      final repo = _FakeAvailabilityRepo();
      final bloc = AvailabilityBloc(repository: repo);

      bloc.add(const AvailabilityLoadRequested());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<AvailabilityState>(
            (s) => s.status == AvailabilityStatus.loading,
          ),
          predicate<AvailabilityState>(
            (s) =>
                s.status == AvailabilityStatus.loaded &&
                s.availabilities.length == 1 &&
                s.shiftRequests.length == 2,
          ),
        ]),
      );

      await bloc.close();
    },
  );

  testWidgets(
    'AvailabilityPage renders calendar, schedules and shift requests',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeAvailabilityRepo();
      final bloc = AvailabilityBloc(repository: repo);
      addTearDown(bloc.close);

      await tester.pumpWidget(MaterialApp(home: AvailabilityPage(bloc: bloc)));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Availability & Shifts'), findsOneWidget);
      expect(find.text('Post Availability'), findsOneWidget);
      expect(find.text('Post Shift Req'), findsOneWidget);
      expect(find.text('Dr. Test Doctor'), findsOneWidget);

      // Switch to Shift Requirements tab
      await tester.tap(find.textContaining('Shift Requirements'));
      await tester.pumpAndSettle();

      expect(find.text('Incoming Requests (2)'), findsOneWidget);
      expect(find.text('Apollo Hospital'), findsOneWidget);
      expect(find.text('PENDING YOUR RESPONSE'), findsOneWidget);
      expect(find.text('Fortis Healthcare'), findsOneWidget);
      expect(find.text('AWAITING HOSPITAL CONFIRMATION'), findsOneWidget);

      // Switch to My Posts tab
      await tester.tap(find.text('My Posts'));
      await tester.pumpAndSettle();

      expect(find.text('Available for Locum'), findsOneWidget);
      expect(find.text('Active Schedules (1)'), findsOneWidget);
    },
  );
}
