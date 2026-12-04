import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/job_applications_response_model.dart';

abstract class ApplicationsRemoteDataSource {
  Future<JobApplicationsResponseModel> getMyApplications({
    String? status,
    int page = 1,
    int pageSize = 20,
  });
}

class ApplicationsRemoteDataSourceImpl implements ApplicationsRemoteDataSource {
  final ApiClient apiClient;

  ApplicationsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<JobApplicationsResponseModel> getMyApplications({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      if (status != null && status.isNotEmpty) 'status': status,
    };

    final data = await apiClient.get(
      ApiEndpoints.myApplications,
      queryParameters: queryParams,
    );

    return JobApplicationsResponseModel.fromJson(
      (data as Map).cast<String, dynamic>(),
    );
  }
}
