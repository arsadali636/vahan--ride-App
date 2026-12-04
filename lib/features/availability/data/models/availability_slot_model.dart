import 'package:equatable/equatable.dart';

import '../../domain/entities/availability_slot.dart';

/// Wire model for `SlotOut` and `SlotCreate`.
class AvailabilitySlotModel extends Equatable {
  final String? id;
  final String slotDate;
  final String startTime;
  final String endTime;
  final bool isBooked;

  const AvailabilitySlotModel({
    this.id,
    required this.slotDate,
    required this.startTime,
    required this.endTime,
    this.isBooked = false,
  });

  factory AvailabilitySlotModel.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlotModel(
      id: json['id'] as String?,
      slotDate: json['slot_date'] as String? ?? '',
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      isBooked: json['is_booked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slot_date': slotDate,
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  AvailabilitySlot toEntity() {
    return AvailabilitySlot(
      id: id ?? '',
      slotDate: slotDate,
      startTime: startTime,
      endTime: endTime,
      isBooked: isBooked,
    );
  }

  @override
  List<Object?> get props => [id, slotDate, startTime, endTime, isBooked];
}
