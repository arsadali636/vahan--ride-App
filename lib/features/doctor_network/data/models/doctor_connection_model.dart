import 'package:equatable/equatable.dart';

import '../../domain/entities/doctor_connection.dart';

class DoctorConnectionModel extends Equatable {
  final String id;
  final String senderId;
  final String receiverId;
  final String status;
  final String createdAt;

  const DoctorConnectionModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
  });

  factory DoctorConnectionModel.fromJson(Map<String, dynamic> json) {
    return DoctorConnectionModel(
      id: json['id'] as String? ?? '',
      senderId: (json['sender_id'] ?? json['senderId']) as String? ?? '',
      receiverId: (json['receiver_id'] ?? json['receiverId']) as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'status': status,
      'created_at': createdAt,
    };
  }

  DoctorConnection toEntity() {
    return DoctorConnection(
      id: id,
      senderId: senderId,
      receiverId: receiverId,
      status: status,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, senderId, receiverId, status, createdAt];
}

class ConnectionsResponseModel extends Equatable {
  final int total;
  final int page;
  final List<DoctorConnectionModel> results;

  const ConnectionsResponseModel({
    required this.total,
    required this.page,
    required this.results,
  });

  factory ConnectionsResponseModel.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'] as List? ?? const [];
    return ConnectionsResponseModel(
      total: json['total'] as int? ?? rawResults.length,
      page: json['page'] as int? ?? 1,
      results: rawResults
          .map(
            (e) => DoctorConnectionModel.fromJson(
              (e as Map).cast<String, dynamic>(),
            ),
          )
          .toList(),
    );
  }

  @override
  List<Object?> get props => [total, page, results];
}
