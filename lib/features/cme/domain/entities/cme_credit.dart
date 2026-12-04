import 'package:equatable/equatable.dart';

/// Domain entity representing a doctor's Continuing Medical Education (CME) credit.
class CmeCredit extends Equatable {
  final String id;
  final String title;
  final String? provider;
  final double credits;
  final String completionDate;
  final String status;
  final String? eventId;
  final String? certificateFileId;
  final String? createdAt;

  const CmeCredit({
    required this.id,
    required this.title,
    this.provider,
    required this.credits,
    required this.completionDate,
    required this.status,
    this.eventId,
    this.certificateFileId,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    provider,
    credits,
    completionDate,
    status,
    eventId,
    certificateFileId,
    createdAt,
  ];
}
