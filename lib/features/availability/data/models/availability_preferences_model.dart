import 'package:equatable/equatable.dart';

import '../../domain/entities/availability_preferences.dart';

/// Wire model for `AvailabilityPreferences`.
class AvailabilityPreferencesModel extends Equatable {
  final List<String> preferredAvailabilityTypes;
  final int? preferredRadiusKm;
  final String? minimumCompensation;
  final String currency;
  final bool autoAccept;

  const AvailabilityPreferencesModel({
    this.preferredAvailabilityTypes = const [],
    this.preferredRadiusKm,
    this.minimumCompensation,
    this.currency = 'INR',
    this.autoAccept = false,
  });

  factory AvailabilityPreferencesModel.fromJson(Map<String, dynamic> rawJson) {
    final json = (rawJson['preferences'] is Map)
        ? (rawJson['preferences'] as Map).cast<String, dynamic>()
        : rawJson;
    return AvailabilityPreferencesModel(
      preferredAvailabilityTypes:
          (json['preferred_availability_types'] as List? ?? const [])
              .map((e) => e as String)
              .toList(),
      preferredRadiusKm: json['preferred_radius_km'] as int?,
      minimumCompensation: json['minimum_compensation']?.toString(),
      currency: json['currency'] as String? ?? 'INR',
      autoAccept: json['auto_accept'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'preferred_availability_types': preferredAvailabilityTypes,
      if (preferredRadiusKm != null) 'preferred_radius_km': preferredRadiusKm,
      'currency': currency,
      'auto_accept': autoAccept,
    };
  }

  AvailabilityPreferencesEntity toEntity() {
    return AvailabilityPreferencesEntity(
      preferredAvailabilityTypes: preferredAvailabilityTypes,
      preferredRadiusKm: preferredRadiusKm,
      minimumCompensation: minimumCompensation,
      currency: currency,
      autoAccept: autoAccept,
    );
  }

  @override
  List<Object?> get props => [
    preferredAvailabilityTypes,
    preferredRadiusKm,
    minimumCompensation,
    currency,
    autoAccept,
  ];
}
