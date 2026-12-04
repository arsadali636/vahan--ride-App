import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/features/hospital/data/models/hospital_model.dart';

void main() {
  group('HospitalModel', () {
    test('parses from valid JSON correctly', () {
      final json = {
        'id': 'hosp-123',
        'name': 'Apollo Hospitals Delhi',
        'type': 'HOSPITAL',
        'about': 'Premier super-specialty hospital in Delhi NCR',
        'location': {
          'city': 'New Delhi',
          'state': 'Delhi',
          'pincode': '110076',
        },
        'bed_count': 500,
        'phone': '011-26925858',
        'email': 'delhi@apollohospitals.com',
        'website': 'https://delhi.apollohospitals.com',
        'verification_status': 'VERIFIED',
        'logo_file_id': 'file-logo-1',
        'created_at': '2026-01-15T08:00:00Z',
      };

      final hospital = HospitalModel.fromJson(json);

      expect(hospital.id, equals('hosp-123'));
      expect(hospital.name, equals('Apollo Hospitals Delhi'));
      expect(hospital.type, equals('HOSPITAL'));
      expect(hospital.about, contains('Premier'));
      expect(hospital.city, equals('New Delhi'));
      expect(hospital.state, equals('Delhi'));
      expect(hospital.pincode, equals('110076'));
      expect(hospital.bedCount, equals(500));
      expect(hospital.phone, equals('011-26925858'));
      expect(hospital.email, equals('delhi@apollohospitals.com'));
      expect(hospital.isVerified, isTrue);
      expect(hospital.verificationStatus, equals('VERIFIED'));
      expect(hospital.logoFileId, equals('file-logo-1'));
    });

    test('handles missing or null JSON fields gracefully with defaults', () {
      final json = <String, dynamic>{};

      final hospital = HospitalModel.fromJson(json);

      expect(hospital.id, isEmpty);
      expect(hospital.name, isEmpty);
      expect(hospital.type, equals('HOSPITAL'));
      expect(hospital.about, isNull);
      expect(hospital.city, isNull);
      expect(hospital.bedCount, isNull);
      expect(hospital.isVerified, isFalse);
      expect(hospital.verificationStatus, equals('UNVERIFIED'));
    });
  });

  group('HospitalCandidateModel', () {
    test('parses candidate from valid JSON correctly', () {
      final json = {
        'id': 'cand-901',
        'full_name': 'Dr. Arjun Sharma',
        'headline': 'Consultant Cardiologist',
        'experience_years': 8.5,
        'verification_status': 'VERIFIED',
        'open_to_opportunities': true,
        'location': {
          'city': 'New Delhi',
          'state': 'Delhi',
        },
        'primary_specialization_id': 'spec-cardio',
      };

      final candidate = HospitalCandidateModel.fromJson(json);

      expect(candidate.id, equals('cand-901'));
      expect(candidate.fullName, equals('Dr. Arjun Sharma'));
      expect(candidate.headline, equals('Consultant Cardiologist'));
      expect(candidate.experienceYears, equals(8.5));
      expect(candidate.verificationStatus, equals('VERIFIED'));
      expect(candidate.openToOpportunities, isTrue);
      expect(candidate.city, equals('New Delhi'));
      expect(candidate.state, equals('Delhi'));
      expect(candidate.primarySpecializationId, equals('spec-cardio'));
    });

    test('handles fallback defaults when candidate fields are null', () {
      final json = <String, dynamic>{};

      final candidate = HospitalCandidateModel.fromJson(json);

      expect(candidate.id, isEmpty);
      expect(candidate.fullName, isEmpty);
      expect(candidate.experienceYears, isNull);
      expect(candidate.verificationStatus, equals('UNVERIFIED'));
      expect(candidate.openToOpportunities, isTrue);
    });
  });
}
