import 'package:equatable/equatable.dart';

/// Domain entity representing doctor's availability preferences.
class AvailabilityPreferencesEntity extends Equatable {
  final List<String> preferredAvailabilityTypes;
  final int? preferredRadiusKm;
  final String? minimumCompensation;
  final String currency;
  final bool autoAccept;

  const AvailabilityPreferencesEntity({
    this.preferredAvailabilityTypes = const [],
    this.preferredRadiusKm,
    this.minimumCompensation,
    this.currency = 'INR',
    this.autoAccept = false,
  });

  @override
  List<Object?> get props => [
    preferredAvailabilityTypes,
    preferredRadiusKm,
    minimumCompensation,
    currency,
    autoAccept,
  ];
}
