import 'package:equatable/equatable.dart';

/// Domain entity representing doctor's privacy and visibility preferences.
class PrivacySettings extends Equatable {
  final String profileVisibility;
  final String careerVisibility;

  const PrivacySettings({
    this.profileVisibility = 'DOCTORS_ONLY',
    this.careerVisibility = 'VERIFIED_HOSPITALS_ONLY',
  });

  @override
  List<Object?> get props => [profileVisibility, careerVisibility];
}
