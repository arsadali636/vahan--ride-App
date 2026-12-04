import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/home_response_model.dart';

/// Remote data source for the home dashboard endpoint.
abstract class HomeRemoteDataSource {
  /// Fetches the home dashboard data (stats, urgent jobs, suggested doctors).
  Future<HomeResponseModel> getHomeData();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<HomeResponseModel> getHomeData() async {
    final data = await apiClient.get(ApiEndpoints.feedHome);
    var model = HomeResponseModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );

    // Direct unread-count synchronization from /api/v1/notifications/unread-count/
    try {
      final unreadRes = await apiClient.get(
        ApiEndpoints.notificationsUnreadCount,
      );
      final unreadMap =
          (unreadRes is Response ? unreadRes.data : unreadRes) as Map?;
      final count = unreadMap?['unread_count'];
      if (count is num) {
        model = HomeResponseModel(
          doctorCount: model.doctorCount,
          hospitalCount: model.hospitalCount,
          jobCount: model.jobCount,
          urgentJobs: model.urgentJobs,
          suggestedDoctors: model.suggestedDoctors,
          unreadMessages: model.unreadMessages,
          unreadNotifications: count.toInt(),
          pendingConnections: model.pendingConnections,
        );
      }
    } catch (_) {}

    return model;
  }
}
