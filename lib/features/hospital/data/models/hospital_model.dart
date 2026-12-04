import 'package:equatable/equatable.dart';

class HospitalModel extends Equatable {
  final String id;
  final String name;
  final String type;
  final String? about;
  final String? city;
  final String? state;
  final String? pincode;
  final int? bedCount;
  final String? phone;
  final String? email;
  final String? website;
  final String verificationStatus;
  final String? logoFileId;
  final String? createdAt;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.type,
    this.about,
    this.city,
    this.state,
    this.pincode,
    this.bedCount,
    this.phone,
    this.email,
    this.website,
    this.verificationStatus = 'UNVERIFIED',
    this.logoFileId,
    this.createdAt,
  });

  factory HospitalModel.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>?;
    return HospitalModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'HOSPITAL',
      about: json['about'] as String?,
      city: location?['city'] as String?,
      state: location?['state'] as String?,
      pincode: location?['pincode']?.toString(),
      bedCount: json['bed_count'] as int?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      verificationStatus:
          json['verification_status'] as String? ?? 'UNVERIFIED',
      logoFileId: json['logo_file_id'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  bool get isVerified => verificationStatus.toUpperCase() == 'VERIFIED';

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    about,
    city,
    state,
    pincode,
    bedCount,
    phone,
    email,
    website,
    verificationStatus,
    logoFileId,
    createdAt,
  ];
}

class HospitalCandidateModel extends Equatable {
  final String id;
  final String fullName;
  final String? headline;
  final double? experienceYears;
  final String verificationStatus;
  final bool openToOpportunities;
  final String? city;
  final String? state;
  final String? primarySpecializationId;

  const HospitalCandidateModel({
    required this.id,
    required this.fullName,
    this.headline,
    this.experienceYears,
    this.verificationStatus = 'UNVERIFIED',
    this.openToOpportunities = true,
    this.city,
    this.state,
    this.primarySpecializationId,
  });

  factory HospitalCandidateModel.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>?;
    return HospitalCandidateModel(
      id: json['id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      headline: json['headline'] as String?,
      experienceYears: (json['experience_years'] as num?)?.toDouble(),
      verificationStatus:
          json['verification_status'] as String? ?? 'UNVERIFIED',
      openToOpportunities: json['open_to_opportunities'] as bool? ?? true,
      city: location?['city'] as String?,
      state: location?['state'] as String?,
      primarySpecializationId: json['primary_specialization_id'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    fullName,
    headline,
    experienceYears,
    verificationStatus,
    openToOpportunities,
    city,
    state,
    primarySpecializationId,
  ];
}
