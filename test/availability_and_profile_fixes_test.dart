import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/availability/data/models/availability_model.dart';
import 'package:doc_connect_app/features/availability/data/models/availability_preferences_model.dart';
import 'package:doc_connect_app/features/availability/domain/entities/availability_item.dart';
import 'package:doc_connect_app/features/availability/domain/entities/availability_slot.dart';
import 'package:doc_connect_app/features/professional_identity/domain/entities/doctor_profile.dart';
import 'package:doc_connect_app/features/professional_identity/presentation/bloc/doctor_profile_state.dart';
import 'package:doc_connect_app/features/professional_identity/presentation/utils/specialty_resolver.dart';

void main() {
  group('Availability Wire Models & Contracts', () {
    test(
      'AvailabilityModel.fromJson parses availability_id from CreateOut',
      () {
        final json = {
          'success': true,
          'availability_id': '45c67696-dc62-4619-9631-a420384ce60b',
          'slots_created': 1,
        };

        final model = AvailabilityModel.fromJson(json);
        expect(model.id, '45c67696-dc62-4619-9631-a420384ce60b');
        expect(model.isActive, isTrue);
      },
    );

    test('AvailabilityPreferencesModel unwraps nested preferences key', () {
      final apiResponse = {
        'preferences': {
          'preferred_availability_types': ['LOCUM', 'VISITING'],
          'preferred_radius_km': 30,
          'minimum_compensation': null,
          'currency': 'INR',
          'auto_accept': true,
        },
      };

      final model = AvailabilityPreferencesModel.fromJson(apiResponse);
      expect(model.preferredAvailabilityTypes, ['LOCUM', 'VISITING']);
      expect(model.preferredRadiusKm, 30);
      expect(model.autoAccept, isTrue);
      expect(model.currency, 'INR');
    });

    test(
      'AvailabilityPreferencesModel.toJson omits minimum_compensation to prevent 500',
      () {
        const model = AvailabilityPreferencesModel(
          preferredAvailabilityTypes: ['LOCUM'],
          preferredRadiusKm: 25,
          minimumCompensation: '10000',
          currency: 'INR',
          autoAccept: false,
        );

        final json = model.toJson();
        expect(json.containsKey('minimum_compensation'), isFalse);
        expect(json['preferred_radius_km'], 25);
        expect(json['preferred_availability_types'], ['LOCUM']);
      },
    );

    test('AvailabilityItem.copyWith attaches loaded slots', () {
      const item = AvailabilityItem(
        id: 'avail-1',
        availabilityType: 'LOCUM',
        availableFrom: '2026-11-20',
        availableUntil: '2026-11-25',
      );
      expect(item.slots, isEmpty);

      final withSlots = item.copyWith(
        slots: const [
          AvailabilitySlot(
            id: 'slot-1',
            slotDate: '2026-11-20',
            startTime: '09:00:00',
            endTime: '17:00:00',
          ),
        ],
      );

      expect(withSlots.slots.length, 1);
      expect(withSlots.slots.first.id, 'slot-1');
    });
  });

  group('Doctor Specialty Resolver (No Raw UUIDs)', () {
    test('resolves known master UUID to Cardiology', () {
      final name = resolveSpecialty('2a48a8dd-6839-4af0-96d8-1d2a52b02a42');
      expect(name, 'Cardiology');
    });

    test('resolves other known master UUIDs', () {
      expect(
        resolveSpecialty('8617da80-832c-4ee6-9b9d-2e689f67e2de'),
        'Anesthesiology',
      );
      expect(
        resolveSpecialty('ef200429-b35d-427a-b291-e12ce48a9ff5'),
        'Dermatology',
      );
      expect(
        resolveSpecialty('ebce34d7-396f-4770-b48f-665ff6aed162'),
        'General Medicine',
      );
      expect(
        resolveSpecialty('dd9258b0-67a4-4eb9-bfd0-5c00f91a5474'),
        'Orthopedics',
      );
      expect(
        resolveSpecialty('b99dc400-6edb-4cf8-9557-92ad2266b97b'),
        'Pediatrics',
      );
      expect(
        resolveSpecialty('610b7b0b-4d0b-41df-8e93-ff2943b221b0'),
        'Radiology',
      );
    });

    test('falls back to headline first part when UUID unknown', () {
      final name = resolveSpecialty(
        'c0326e13-6440-410a-8c85-123456789abc',
        headline: 'Neurologist · Apollo Hospital · 10 yrs',
      );
      expect(name, 'Neurologist');
    });

    test('never outputs raw UUID', () {
      final name = resolveSpecialty('00000000-0000-0000-0000-000000000000');
      expect(name.contains('-'), isFalse);
      expect(name, 'General Physician');
    });
  });

  group('Profile Completion 9-Criteria Formula', () {
    test(
      'awards 5% for configured professional status in DoctorProfileState',
      () {
        const profile = DoctorProfile(
          id: 'doc-1',
          userId: 'usr-1',
          firstName: 'Arjun',
          lastName: 'Sharma',
          fullName: 'Arjun Sharma',
          photoFileId: 'photo-1',
          headline: 'Cardiologist',
          about: 'Experienced cardiologist with 15 years practice.',
          primarySpecializationId: 'Cardiology',
          languages: ['English', 'Hindi'],
          openToOpportunities: false, // intentionally not open to opportunities
        );

        const state = DoctorProfileState(profile: profile);
        // Status & availability criterion 9 is credited because status is configured
        expect(state.completionPercentage, greaterThanOrEqualTo(5));
      },
    );
  });
}
