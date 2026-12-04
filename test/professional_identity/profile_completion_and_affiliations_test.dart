import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/features/professional_identity/data/models/doctor_affiliation_model.dart';
import 'package:doc_connect_app/features/professional_identity/data/models/professional_status_model.dart';
import 'package:doc_connect_app/features/professional_identity/domain/entities/doctor_profile.dart';
import 'package:doc_connect_app/features/professional_identity/domain/entities/doctor_verification_status.dart';

void main() {
  group('DoctorAffiliationModel', () {
    test('serializes to and from JSON correctly', () {
      final json = {
        'id': 'aff-123',
        'hospital_name': 'Kailash Hospital, Noida',
        'role': 'Consultant Physician',
        'start_date': '2023-01-01',
        'end_date': null,
        'is_current': true,
      };

      final model = DoctorAffiliationModel.fromJson(json);
      expect(model.id, 'aff-123');
      expect(model.hospitalName, 'Kailash Hospital, Noida');
      expect(model.role, 'Consultant Physician');
      expect(model.startDate, '2023-01-01');
      expect(model.endDate, isNull);
      expect(model.isCurrent, isTrue);

      final serialized = model.toJson();
      expect(serialized['hospital_name'], 'Kailash Hospital, Noida');
      expect(serialized['role'], 'Consultant Physician');
      expect(serialized['start_date'], '2023-01-01');
      expect(serialized['is_current'], isTrue);
    });

    test('handles missing and null fields gracefully', () {
      final model = DoctorAffiliationModel.fromJson({});
      expect(model.hospitalName, '');
      expect(model.role, '');
      expect(model.isCurrent, isFalse);
    });
  });

  group('ProfessionalStatusModel', () {
    test(
      'serializes correctly with openToOpportunities and careerVisibility',
      () {
        const model = ProfessionalStatusModel(
          openToOpportunities: false,
          careerVisibility: 'HIDDEN',
        );
        final json = model.toJson();
        expect(json['open_to_opportunities'], isFalse);
        expect(json['career_visibility'], 'HIDDEN');

        final fromJson = ProfessionalStatusModel.fromJson(json);
        expect(fromJson.openToOpportunities, isFalse);
        expect(fromJson.careerVisibility, 'HIDDEN');
      },
    );
  });

  group('DoctorProfile 9-Criteria Completion Formula', () {
    const fullProfile = DoctorProfile(
      id: 'doc-1',
      userId: 'user-1',
      firstName: 'Dr. Mohd',
      lastName: 'Arsad Ali',
      fullName: 'Dr. Mohd Arsad Ali',
      photoFileId: 'photo-123',
      headline: 'Consultant Physician',
      about:
          'Consultant Physician with 6+ years of experience in internal medicine.',
      primarySpecializationId: 'spec-gen-med',
      clinicalInterests: ['Diabetes', 'Hypertension'],
      languages: ['English', 'Hindi'],
      openToOpportunities: true,
      verificationStatus: DoctorVerificationStatus.verified,
      isVerified: true,
    );

    test('reaches 100% when all 9 criteria are met', () {
      final score = fullProfile.calculateCompletionPercentage(
        qualifications: ['MBBS', 'MD'],
        registrations: ['Reg-123'],
        experiences: ['Exp-1'],
        affiliations: ['Aff-1'],
        hasAvailabilityOrConfiguredStatus: true,
      );
      expect(score, 100);
    });

    test(
      'handles missing photo (only gets 10% instead of 15% for basic info)',
      () {
        final profileNoPhoto = fullProfile.copyWith(photoFileId: '');
        final score = profileNoPhoto.calculateCompletionPercentage(
          qualifications: ['MBBS'],
          registrations: ['Reg-123'],
          experiences: ['Exp-1'],
          affiliations: ['Aff-1'],
          hasAvailabilityOrConfiguredStatus: true,
        );
        // 100 - 5 (photo) = 95
        expect(score, 95);
      },
    );

    test('handles incomplete name (0% for basic info)', () {
      final profileNoName = fullProfile.copyWith(firstName: '', lastName: '');
      final score = profileNoName.calculateCompletionPercentage(
        qualifications: ['MBBS'],
        registrations: ['Reg-123'],
        experiences: ['Exp-1'],
        affiliations: ['Aff-1'],
        hasAvailabilityOrConfiguredStatus: true,
      );
      // 100 - 10 (name) = 90
      expect(score, 90);
    });

    test('handles partial headline/about (headline only: 5%)', () {
      final profileHeadlineOnly = fullProfile.copyWith(about: '');
      final score = profileHeadlineOnly.calculateCompletionPercentage(
        qualifications: ['MBBS'],
        registrations: ['Reg-123'],
        experiences: ['Exp-1'],
        affiliations: ['Aff-1'],
        hasAvailabilityOrConfiguredStatus: true,
      );
      // 100 - 5 (about) = 95
      expect(score, 95);
    });

    test(
      'doctor with intentional unavailable status gets full 5% completion credit',
      () {
        // Doctor intentionally sets openToOpportunities = false
        final unavailableProfile = fullProfile.copyWith(
          openToOpportunities: false,
        );
        final score = unavailableProfile.calculateCompletionPercentage(
          qualifications: ['MBBS'],
          registrations: ['Reg-123'],
          experiences: ['Exp-1'],
          affiliations: ['Aff-1'],
          // Explicitly configured status
          hasAvailabilityOrConfiguredStatus: true,
        );
        expect(score, 100);
      },
    );

    test('empty profile starts at 0%', () {
      const emptyProfile = DoctorProfile(
        id: 'doc-empty',
        userId: 'user-empty',
        firstName: '',
        lastName: '',
        fullName: '',
      );
      final score = emptyProfile.calculateCompletionPercentage();
      expect(score, 0);
    });
  });
}
