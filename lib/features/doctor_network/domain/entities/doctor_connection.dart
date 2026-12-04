import 'package:equatable/equatable.dart';

/// Represents a professional connection between two doctors.
class DoctorConnection extends Equatable {
  final String id;
  final String senderId;
  final String receiverId;
  final String status;
  final String createdAt;

  const DoctorConnection({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
  });

  bool get isAccepted => status.toUpperCase() == 'ACCEPTED';
  bool get isPending => status.toUpperCase() == 'PENDING';

  @override
  List<Object?> get props => [id, senderId, receiverId, status, createdAt];
}
