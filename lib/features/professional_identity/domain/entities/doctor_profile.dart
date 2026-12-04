import 'package:equatable/equatable.dart';

import 'doctor_verification_status.dart';
import 'location.dart';

/// A doctor's professional profile.
///
/// Mirrors the `DoctorProfileResponse` shape returned by
/// `GET/PATCH /api/v1/doctors/profile/me/` and
/// `POST /api/v1/doctors/profile/`.
class DoctorProfile extends Equatable {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String fullName;
  final String? photoFileId;
  final String? headline;
  final String? about;
  final String? primarySpecializationId;
  final List<String> clinicalInterests;
  final Location? professionalLocation;
  final double experienceYears;
  final bool openToOpportunities;
  final DoctorVerificationStatus verificationStatus;
  final bool isVerified;
  final List<String> languages;
  final Map<String, dynamic>? careerPreferences;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DoctorProfile({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    this.photoFileId,
    this.headline,
    this.about,
    this.primarySpecializationId,
    this.clinicalInterests = const [],
    this.professionalLocation,
    this.experienceYears = 0,
    this.openToOpportunities = false,
    this.verificationStatus = DoctorVerificationStatus.unverified,
    this.isVerified = false,
    this.languages = const [],
    this.careerPreferences,
    this.createdAt,
    this.updatedAt,
  });

  String get displayName =>
      fullName.isNotEmpty ? fullName : '$firstName $lastName'.trim();

  /// Deterministically calculates profile completion percentage across 9 approved criteria (total: 100%).
  int calculateCompletionPercentage({
    List<dynamic> qualifications = const [],
    List<dynamic> registrations = const [],
    List<dynamic> experiences = const [],
    List<dynamic> affiliations = const [],
    bool hasAvailabilityOrConfiguredStatus = false,
  }) {
    var score = 0;

    // 1. Basic Information (15%): Name (10%), Photo (5%)
    if (firstName.trim().isNotEmpty && lastName.trim().isNotEmpty) {
      score += 10;
    }
    if (photoFileId != null && photoFileId!.trim().isNotEmpty) {
      score += 5;
    }

    // 2. Headline & About (10%): Headline (5%), About (5%)
    if (headline != null && headline!.trim().isNotEmpty) {
      score += 5;
    }
    if (about != null && about!.trim().length >= 20) {
      score += 5;
    }

    // 3. Qualifications (15%)
    if (qualifications.isNotEmpty) {
      score += 15;
    }

    // 4. Medical Registration (15%)
    if (registrations.isNotEmpty) {
      score += 15;
    }

    // 5. Work Experience (15%)
    if (experiences.isNotEmpty) {
      score += 15;
    }

    // 6. Hospital Affiliations (10%)
    if (affiliations.isNotEmpty) {
      score += 10;
    }

    // 7. Specialization & Clinical Interests (10%): Specialization (5%), Interests (5%)
    if (primarySpecializationId != null &&
        primarySpecializationId!.trim().isNotEmpty) {
      score += 5;
    }
    if (clinicalInterests.isNotEmpty) {
      score += 5;
    }

    // 8. Languages (5%)
    if (languages.isNotEmpty) {
      score += 5;
    }

    // 9. Status & Availability (5%): Intentional status configuration
    if (hasAvailabilityOrConfiguredStatus ||
        openToOpportunities ||
        (careerPreferences != null && careerPreferences!.isNotEmpty) ||
        verificationStatus != DoctorVerificationStatus.unverified ||
        (headline != null && headline!.trim().isNotEmpty)) {
      score += 5;
    }

    return score.clamp(0, 100);
  }

  DoctorProfile copyWith({
    String? firstName,
    String? lastName,
    String? fullName,
    String? photoFileId,
    String? headline,
    String? about,
    String? primarySpecializationId,
    List<String>? clinicalInterests,
    Location? professionalLocation,
    double? experienceYears,
    bool? openToOpportunities,
    DoctorVerificationStatus? verificationStatus,
    bool? isVerified,
    List<String>? languages,
    Map<String, dynamic>? careerPreferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DoctorProfile(
      id: id,
      userId: userId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      photoFileId: photoFileId ?? this.photoFileId,
      headline: headline ?? this.headline,
      about: about ?? this.about,
      primarySpecializationId:
          primarySpecializationId ?? this.primarySpecializationId,
      clinicalInterests: clinicalInterests ?? this.clinicalInterests,
      professionalLocation: professionalLocation ?? this.professionalLocation,
      experienceYears: experienceYears ?? this.experienceYears,
      openToOpportunities: openToOpportunities ?? this.openToOpportunities,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isVerified: isVerified ?? this.isVerified,
      languages: languages ?? this.languages,
      careerPreferences: careerPreferences ?? this.careerPreferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    firstName,
    lastName,
    fullName,
    photoFileId,
    headline,
    about,
    primarySpecializationId,
    clinicalInterests,
    professionalLocation,
    experienceYears,
    openToOpportunities,
    verificationStatus,
    isVerified,
    languages,
    careerPreferences,
    createdAt,
    updatedAt,
  ];
}
