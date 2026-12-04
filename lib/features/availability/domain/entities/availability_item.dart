import 'package:equatable/equatable.dart';

import 'availability_slot.dart';

/// Domain entity representing a doctor's availability window.
class AvailabilityItem extends Equatable {
  final String id;
  final String availabilityType;
  final String availableFrom;
  final String availableUntil;
  final String? minimumCompensation;
  final String currency;
  final String? notes;
  final bool isActive;
  final String? createdAt;
  final List<AvailabilitySlot> slots;

  const AvailabilityItem({
    required this.id,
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

  AvailabilityItem copyWith({
    String? id,
    String? availabilityType,
    String? availableFrom,
    String? availableUntil,
    String? minimumCompensation,
    String? currency,
    String? notes,
    bool? isActive,
    String? createdAt,
    List<AvailabilitySlot>? slots,
  }) {
    return AvailabilityItem(
      id: id ?? this.id,
      availabilityType: availabilityType ?? this.availabilityType,
      availableFrom: availableFrom ?? this.availableFrom,
      availableUntil: availableUntil ?? this.availableUntil,
      minimumCompensation: minimumCompensation ?? this.minimumCompensation,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      slots: slots ?? this.slots,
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
