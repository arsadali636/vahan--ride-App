import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/features/availability/data/datasources/availability_remote_data_source.dart';
import 'package:doc_connect_app/features/availability/data/models/availability_model.dart';
import 'package:doc_connect_app/features/availability/data/models/availability_preferences_model.dart';
import 'package:doc_connect_app/features/availability/data/models/availability_slot_model.dart';
import 'package:doc_connect_app/features/availability/data/models/shift_request_model.dart';
import 'package:doc_connect_app/features/availability/data/models/shift_requirement_model.dart';
import 'package:doc_connect_app/features/availability/data/repositories/availability_repository_impl.dart';
import 'package:doc_connect_app/features/availability/domain/entities/shift_request.dart';

class _FakeAvailabilityRemoteDataSource
    implements AvailabilityRemoteDataSource {
  @override
  Future<List<AvailabilityModel>> listMyAvailabilities({bool? isActive}) async {
    return [
      AvailabilityModel(
        id: 'avail-1',
        availabilityType: 'LOCUM',
        availableFrom: '2026-11-01',
        availableUntil: '2026-11-30',
        minimumCompensation: '10000',
        currency: 'INR',
        slots: const [
          AvailabilitySlotModel(
            id: 'slot-1',
            slotDate: '2026-11-15',
            startTime: '09:00:00',
            endTime: '17:00:00',
            isBooked: false,
          ),
        ],
      ),
    ];
  }

  @override
  Future<AvailabilityModel> createAvailability(
    AvailabilityModel request,
  ) async {
    return request;
  }

  @override
  Future<AvailabilityModel> updateAvailability(
    String availabilityId,
    Map<String, dynamic> update,
  ) async {
    return const AvailabilityModel(
      id: 'avail-1',
      availabilityType: 'LOCUM',
      availableFrom: '2026-11-01',
      availableUntil: '2026-11-30',
    );
  }

  @override
  Future<void> deleteAvailability(String availabilityId) async {}

  @override
  Future<List<AvailabilitySlotModel>> listSlots(String availabilityId) async {
    return const [
      AvailabilitySlotModel(
        id: 'slot-1',
        slotDate: '2026-11-15',
        startTime: '09:00:00',
        endTime: '17:00:00',
        isBooked: false,
      ),
    ];
  }

  @override
  Future<AvailabilitySlotModel> addSlot(
    String availabilityId,
    AvailabilitySlotModel slot,
  ) async {
    return slot;
  }

  @override
  Future<AvailabilitySlotModel> updateSlot(
    String slotId,
    AvailabilitySlotModel slot,
  ) async {
    return slot;
  }

  @override
  Future<void> deleteSlot(String slotId) async {}

  @override
  Future<AvailabilityPreferencesModel> getPreferences() async {
    return const AvailabilityPreferencesModel(
      preferredAvailabilityTypes: ['LOCUM', 'VISITING'],
      preferredRadiusKm: 50,
      minimumCompensation: '12000',
      currency: 'INR',
      autoAccept: false,
    );
  }

  @override
  Future<AvailabilityPreferencesModel> updatePreferences(
    AvailabilityPreferencesModel request,
  ) async {
    return request;
  }

  @override
  Future<List<ShiftRequestModel>> listMyShiftRequests() async {
    return const [
      ShiftRequestModel(
        id: 'shift-1',
        requirementId: 'req-1',
        hospitalName: 'Apollo Hospital',
        requirementDate: '2026-11-20',
        startTime: '08:00:00',
        endTime: '20:00:00',
        compensation: '15000',
        urgency: 'URGENT',
        status: 'REQUESTED',
        requestedAt: '2026-11-01T10:00:00Z',
      ),
      ShiftRequestModel(
        id: 'shift-2',
        requirementId: 'req-2',
        hospitalName: 'Max Healthcare',
        requirementDate: '2026-11-22',
        startTime: '09:00:00',
        endTime: '18:00:00',
        compensation: '12000',
        urgency: 'NORMAL',
        status: 'ACCEPTED_BY_DOCTOR',
        requestedAt: '2026-11-01T12:00:00Z',
      ),
      ShiftRequestModel(
        id: 'shift-3',
        requirementId: 'req-3',
        hospitalName: 'Fortis Hospital',
        requirementDate: '2026-11-25',
        startTime: '10:00:00',
        endTime: '19:00:00',
        compensation: '14000',
        urgency: 'NORMAL',
        status: 'CONFIRMED_BY_HOSPITAL',
        requestedAt: '2026-11-01T14:00:00Z',
      ),
    ];
  }

  @override
  Future<Map<String, dynamic>> respondToShiftRequest({
    required String requestId,
    required bool accept,
  }) async {
    return {
      'success': true,
      'status': accept ? 'ACCEPTED_BY_DOCTOR' : 'DECLINED_BY_DOCTOR',
    };
  }

  @override
  Future<List<ShiftRequirementModel>> listShiftRequirements({
    String? urgency,
    String? city,
    String? specialty,
    int page = 1,
    int pageSize = 20,
  }) async {
    return const [
      ShiftRequirementModel(
        id: 'shift-1',
        hospitalId: 'hosp-1',
        specialtyId: '8617da80-832c-4ee6-9b9d-2e689f67e2de',
        requirementDate: '2026-11-20',
        startTime: '08:00:00',
        endTime: '20:00:00',
        city: 'Mumbai',
        state: 'Maharashtra',
        compensation: '15000',
        doctorsRequired: 1,
        urgency: 'URGENT',
        createdAt: '2026-11-01T10:00:00Z',
      ),
    ];
  }

  @override
  Future<bool> requestShift(String requirementId) async => true;

  @override
  Future<ShiftRequirementModel> postShiftRequirement(
    ShiftRequirementModel requirement,
  ) async => requirement;

  @override
  Future<List<Map<String, dynamic>>> listAvailableDoctors({
    String? availabilityType,
    String? city,
  }) async {
    return const [
      {
        'id': 'doc-1',
        'full_name': 'Dr. Test Doctor',
        'city': 'Mumbai',
        'state': 'Maharashtra',
      },
    ];
  }
}

void main() {
  group('ShiftRequestEntity Workflow Validation', () {
    test('ACCEPTED_BY_DOCTOR is never treated as confirmed', () {
      const acceptedShift = ShiftRequestEntity(
        id: 'shift-accepted',
        requirementId: 'req-1',
        hospitalName: 'City Hospital',
        requirementDate: '2026-11-18',
        startTime: '09:00:00',
        endTime: '17:00:00',
        compensation: '10000',
        urgency: 'NORMAL',
        status: 'ACCEPTED_BY_DOCTOR',
        requestedAt: '2026-11-01T00:00:00Z',
      );

      expect(acceptedShift.isConfirmed, isFalse);
      expect(acceptedShift.isAwaitingConfirmation, isTrue);
    });

    test('CONFIRMED_BY_HOSPITAL is the only state treated as confirmed', () {
      const confirmedShift = ShiftRequestEntity(
        id: 'shift-confirmed',
        requirementId: 'req-2',
        hospitalName: 'Metro Hospital',
        requirementDate: '2026-11-19',
        startTime: '09:00:00',
        endTime: '17:00:00',
        compensation: '12000',
        urgency: 'URGENT',
        status: 'CONFIRMED_BY_HOSPITAL',
        requestedAt: '2026-11-01T00:00:00Z',
      );

      expect(confirmedShift.isConfirmed, isTrue);
      expect(confirmedShift.isAwaitingConfirmation, isFalse);
    });
  });

  group('AvailabilityRepositoryImpl', () {
    late _FakeAvailabilityRemoteDataSource fakeDataSource;
    late AvailabilityRepositoryImpl repository;

    setUp(() {
      fakeDataSource = _FakeAvailabilityRemoteDataSource();
      repository = AvailabilityRepositoryImpl(remoteDataSource: fakeDataSource);
    });

    test('listMyAvailabilities returns mapped items and slots', () async {
      final items = await repository.listMyAvailabilities();
      expect(items.length, 1);
      expect(items.first.availabilityType, 'LOCUM');
      expect(items.first.slots.length, 1);
      expect(items.first.slots.first.slotDate, '2026-11-15');
    });

    test('getPreferences returns preference settings', () async {
      final prefs = await repository.getPreferences();
      expect(prefs.preferredAvailabilityTypes, contains('LOCUM'));
      expect(prefs.preferredRadiusKm, 50);
      expect(prefs.currency, 'INR');
    });

    test('respondToShiftRequest passes accept boolean correctly', () async {
      final res = await repository.respondToShiftRequest(
        requestId: 'shift-1',
        accept: true,
      );
      expect(res['success'], isTrue);
      expect(res['status'], 'ACCEPTED_BY_DOCTOR');
    });
  });
}
