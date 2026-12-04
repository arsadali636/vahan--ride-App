import 'package:equatable/equatable.dart';

/// Domain entity representing a doctor's calendar availability slot.
class AvailabilitySlot extends Equatable {
  final String id;
  final String slotDate;
  final String startTime;
  final String endTime;
  final bool isBooked;

  const AvailabilitySlot({
    required this.id,
    required this.slotDate,
    required this.startTime,
    required this.endTime,
    this.isBooked = false,
  });

  @override
  List<Object?> get props => [id, slotDate, startTime, endTime, isBooked];
}
