import 'package:equatable/equatable.dart';

abstract class CmeEvent extends Equatable {
  const CmeEvent();

  @override
  List<Object?> get props => [];
}

class CmeLoadRequested extends CmeEvent {
  const CmeLoadRequested();
}

class CmeLogRequested extends CmeEvent {
  final String title;
  final double credits;
  final String completionDate;
  final String? provider;
  final String? eventId;
  final String? certificateFileId;

  const CmeLogRequested({
    required this.title,
    required this.credits,
    required this.completionDate,
    this.provider,
    this.eventId,
    this.certificateFileId,
  });

  @override
  List<Object?> get props => [
    title,
    credits,
    completionDate,
    provider,
    eventId,
    certificateFileId,
  ];
}

class CmeUploadAndLogRequested extends CmeEvent {
  final String title;
  final double credits;
  final String completionDate;
  final String? provider;
  final List<int> bytes;
  final String filename;
  final String contentType;

  const CmeUploadAndLogRequested({
    required this.title,
    required this.credits,
    required this.completionDate,
    this.provider,
    required this.bytes,
    required this.filename,
    required this.contentType,
  });

  @override
  List<Object?> get props => [
    title,
    credits,
    completionDate,
    provider,
    filename,
    contentType,
  ];
}

class CmeDeleteRequested extends CmeEvent {
  final String creditId;

  const CmeDeleteRequested(this.creditId);

  @override
  List<Object?> get props => [creditId];
}
