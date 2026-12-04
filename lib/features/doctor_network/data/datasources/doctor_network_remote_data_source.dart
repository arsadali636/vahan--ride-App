import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/doctor_connection_model.dart';
import '../models/doctor_search_query_model.dart';
import '../models/doctor_search_response_model.dart';
import '../models/public_doctor_profile_model.dart';

/// Remote data source for doctor discovery and networking endpoints.
///
/// All calls are authenticated (the OpenAPI contract marks both operations
/// with `HTTPBearer`, so [ApiClient.requiresAuth] keeps its default of `true`).
abstract class DoctorNetworkRemoteDataSource {
  /// Searches discoverable doctors.
  ///
  /// Path: `GET /api/v1/doctors/search/` (authenticated).
  Future<DoctorSearchResponseModel> searchDoctors(DoctorSearchQueryModel query);

  /// Fetches a doctor's public profile.
  ///
  /// Path: `GET /api/v1/doctors/profile/{doctor_id}/` (authenticated).
  Future<PublicDoctorProfileModel> getDoctorProfile(String doctorId);

  /// Sends a connection request to another doctor.
  ///
  /// Path: `POST /api/v1/network/connections/request/`.
  Future<DoctorConnectionModel> sendConnectionRequest(String doctorId);

  /// Lists connections by type ('accepted', 'received', 'sent').
  ///
  /// Path: `GET /api/v1/network/connections/`.
  Future<ConnectionsResponseModel> listConnections({
    String type = 'accepted',
    int page = 1,
    int pageSize = 20,
  });

  /// Accepts an incoming connection request.
  ///
  /// Path: `POST /api/v1/network/connections/{connection_id}/accept/`.
  Future<bool> acceptConnection(String connectionId);

  /// Rejects an incoming connection request.
  ///
  /// Path: `POST /api/v1/network/connections/{connection_id}/reject/`.
  Future<bool> rejectConnection(String connectionId);

  /// Removes an existing connection.
  ///
  /// Path: `DELETE /api/v1/network/connections/{connection_id}/`.
  Future<bool> removeConnection(String connectionId);
}

class DoctorNetworkRemoteDataSourceImpl
    implements DoctorNetworkRemoteDataSource {
  DoctorNetworkRemoteDataSourceImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<DoctorSearchResponseModel> searchDoctors(
    DoctorSearchQueryModel query,
  ) async {
    final data = await apiClient.get(
      ApiEndpoints.doctorSearch,
      queryParameters: query.toQueryParameters(),
    );
    return DoctorSearchResponseModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );
  }

  @override
  Future<PublicDoctorProfileModel> getDoctorProfile(String doctorId) async {
    final data = await apiClient.get(ApiEndpoints.doctorProfileById(doctorId));
    return PublicDoctorProfileModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );
  }

  @override
  Future<DoctorConnectionModel> sendConnectionRequest(String doctorId) async {
    final data = await apiClient.post(
      ApiEndpoints.networkConnectionRequest,
      data: {'receiver_id': doctorId},
    );
    return DoctorConnectionModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );
  }

  @override
  Future<ConnectionsResponseModel> listConnections({
    String type = 'accepted',
    int page = 1,
    int pageSize = 20,
  }) async {
    final data = await apiClient.get(
      ApiEndpoints.networkConnections,
      queryParameters: {'type': type, 'page': page, 'page_size': pageSize},
    );
    return ConnectionsResponseModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );
  }

  @override
  Future<bool> acceptConnection(String connectionId) async {
    final data = await apiClient.post(
      ApiEndpoints.networkConnectionAccept(connectionId),
      data: <String, dynamic>{},
    );
    if (data is Map && data['success'] != null) {
      return data['success'] as bool;
    }
    return true;
  }

  @override
  Future<bool> rejectConnection(String connectionId) async {
    final data = await apiClient.post(
      ApiEndpoints.networkConnectionReject(connectionId),
      data: <String, dynamic>{},
    );
    if (data is Map && data['success'] != null) {
      return data['success'] as bool;
    }
    return true;
  }

  @override
  Future<bool> removeConnection(String connectionId) async {
    await apiClient.delete(ApiEndpoints.networkConnectionRemove(connectionId));
    return true;
  }
}
