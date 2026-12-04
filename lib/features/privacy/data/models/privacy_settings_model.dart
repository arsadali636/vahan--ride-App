import 'package:equatable/equatable.dart';

import '../../domain/entities/privacy_settings.dart';

/// Wire model for `PrivacySettingsUpdate`.
class PrivacySettingsModel extends Equatable {
  final String? profileVisibility;
  final String? careerVisibility;

  const PrivacySettingsModel({this.profileVisibility, this.careerVisibility});

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) {
    return PrivacySettingsModel(
      profileVisibility: json['profile_visibility'] as String?,
      careerVisibility: json['career_visibility'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (profileVisibility != null) 'profile_visibility': profileVisibility,
      if (careerVisibility != null) 'career_visibility': careerVisibility,
    };
  }

  PrivacySettings toEntity() {
    return PrivacySettings(
      profileVisibility: profileVisibility ?? 'DOCTORS_ONLY',
      careerVisibility: careerVisibility ?? 'VERIFIED_HOSPITALS_ONLY',
    );
  }

  @override
  List<Object?> get props => [profileVisibility, careerVisibility];
}
