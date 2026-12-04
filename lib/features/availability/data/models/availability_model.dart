import 'package:equatable/equatable.dart';

import '../../domain/entities/availability_item.dart';
import 'availability_slot_model.dart';

/// Wire model for `AvailabilityOut` and `AvailabilityCreate`.
class AvailabilityModel extends Equatable {
  final String? id;
  final String availabilityType;
  final String availableFrom;
  final String availableUntil;
  final String? minimumCompensation;
  final String currency;
  final String? notes;
  final bool isActive;
  final String? createdAt;
  final List<AvailabilitySlotModel> slots;

  const AvailabilityModel({
    this.id,
    required this.availabilityType,
    required this.availableFrom,
    required this.availableUntil,
    this.minimumCompensation,
    this.currency = 'INR',
    this.notes,
    this.isActive = true,
    this.createdAt,
    this.slots = const [],
  });

  factory AvailabilityModel.fromJson(Map<String, dynamic> json) {
    return AvailabilityModel(
      id: (json['id'] ?? json['availability_id']) as String?,
      availabilityType: json['availability_type'] as String? ?? 'LOCUM',
      availableFrom: json['available_from'] as String? ?? '',
      availableUntil: json['available_until'] as String? ?? '',
      minimumCompensation: json['minimum_compensation']?.toString(),
      currency: json['currency'] as String? ?? 'INR',
      notes: json['notes'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] as String?,
      slots: (json['slots'] as List? ?? const [])
          .map(
            (e) => AvailabilitySlotModel.fromJson(
              (e as Map).cast<String, dynamic>(),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'availability_type': availabilityType,
      'available_from': availableFrom,
      'available_until': availableUntil,
      'slots': slots.map((s) => s.toJson()).toList(),
      if (minimumCompensation != null)
        'minimum_compensation': minimumCompensation,
      'currency': currency,
      if (notes != null) 'notes': notes,
    };
  }

  AvailabilityItem toEntity() {
    return AvailabilityItem(
      id: id ?? '',
      availabilityType: availabilityType,
      availableFrom: availableFrom,
      availableUntil: availableUntil,
      minimumCompensation: minimumCompensation,
      currency: currency,
      notes: notes,
      isActive: isActive,
      createdAt: createdAt,
      slots: slots.map((s) => s.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    availabilityType,
    availableFrom,
    availableUntil,
    minimumCompensation,
    currency,
    notes,
    isActive,
    createdAt,
    slots,
  ];
}
