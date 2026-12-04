import 'package:equatable/equatable.dart';

import '../../domain/entities/cme_credit.dart';

/// Wire model for a CME credit record (`CMECreditOut` / `CMECreditIn`).
class CmeCreditModel extends Equatable {
  final String? id;
  final String title;
  final String? provider;
  final double credits;
  final String completionDate;
  final String? status;
  final String? eventId;
  final String? certificateFileId;
  final String? createdAt;

  const CmeCreditModel({
    this.id,
    required this.title,
    this.provider,
    required this.credits,
    required this.completionDate,
    this.status,
    this.eventId,
    this.certificateFileId,
    this.createdAt,
  });

  factory CmeCreditModel.fromJson(Map<String, dynamic> json) {
    return CmeCreditModel(
      id: json['id'] as String?,
      title: json['title'] as String? ?? '',
      provider: json['provider'] as String?,
      credits: (json['credits'] as num? ?? 0).toDouble(),
      completionDate: json['completion_date'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      eventId: json['event_id'] as String?,
      certificateFileId: json['certificate_file_id'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      if (provider != null) 'provider': provider,
      'credits': credits,
      'completion_date': completionDate,
      if (eventId != null) 'event_id': eventId,
      if (certificateFileId != null) 'certificate_file_id': certificateFileId,
    };
  }

  CmeCredit toEntity() {
    return CmeCredit(
      id: id ?? '',
      title: title,
      provider: provider,
      credits: credits,
      completionDate: completionDate,
      status: status ?? 'PENDING',
      eventId: eventId,
      certificateFileId: certificateFileId,
      createdAt: createdAt,
    );
  }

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
