import 'package:equatable/equatable.dart';

/// Domain entity representing a doctor's hospital affiliation.
class DoctorAffiliation extends Equatable {
  final String? id;
  final String hospitalName;
  final String role;
  final String? startDate;
  final String? endDate;
  final bool isCurrent;

  const DoctorAffiliation({
    this.id,
    required this.hospitalName,
    required this.role,
    this.startDate,
    this.endDate,
    this.isCurrent = false,
  });

  @override
  List<Object?> get props => [
    id,
    hospitalName,
    role,
    startDate,
    endDate,
    isCurrent,
  ];
}
