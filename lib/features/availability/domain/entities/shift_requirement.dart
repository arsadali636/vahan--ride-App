import 'package:equatable/equatable.dart';

class ShiftRequirement extends Equatable {
  final String id;
  final String hospitalId;
  final String specialtyId;
  final String requirementDate;
  final String startTime;
  final String endTime;
  final String city;
  final String state;
  final String compensation;
  final String currency;
  final int doctorsRequired;
  final String urgency;
  final String status;
  final String? notes;
  final String createdAt;

  const ShiftRequirement({
    required this.id,
    required this.hospitalId,
    required this.specialtyId,
    required this.requirementDate,
    required this.startTime,
    required this.endTime,
    this.city = '',
    this.state = '',
    required this.compensation,
    this.currency = 'INR',
    this.doctorsRequired = 1,
    this.urgency = 'NORMAL',
    this.status = 'OPEN',
    this.notes,
    required this.createdAt,
  });

  String get locationLabel {
    if (city.isNotEmpty && state.isNotEmpty) return '$city, $state';
    if (city.isNotEmpty) return city;
    return state;
  }

  String get timeLabel => '$startTime - $endTime';

  @override
  List<Object?> get props => [
    id,
    hospitalId,
    specialtyId,
    requirementDate,
    startTime,
    endTime,
    city,
    state,
    compensation,
    currency,
    doctorsRequired,
    urgency,
    status,
    notes,
    createdAt,
  ];
}
