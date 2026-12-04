import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/jobs_model.dart';

abstract class JobsRemoteDataSource {
  Future<JobListResponseModel> getJobs({
    String? search,
    String? jobType,
    String? city,
    bool? isUrgent,
    int page = 1,
    int pageSize = 20,
  });

  Future<JobDetailModel> getJobDetail(String jobId);

  Future<Map<String, dynamic>> applyToJob(String jobId, {String? cvFileId});

  Future<bool> withdrawJob(String jobId);

  Future<bool> saveJob(String jobId);

  Future<bool> unsaveJob(String jobId);

  Future<List<String>> getSavedJobIds();
}

class JobsRemoteDataSourceImpl implements JobsRemoteDataSource {
  final ApiClient apiClient;

  JobsRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<JobListResponseModel> getJobs({
    String? search,
    String? jobType,
    String? city,
    bool? isUrgent,
    int page = 1,
    int pageSize = 20,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (jobType != null && jobType.isNotEmpty && jobType != 'ALL')
        'job_type': jobType,
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      // ignore: use_null_aware_elements
      if (isUrgent != null) 'is_urgent': isUrgent,
    };

    final data = await apiClient.get(ApiEndpoints.jobs, queryParameters: query);

    return JobListResponseModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<JobDetailModel> getJobDetail(String jobId) async {
    final data = await apiClient.get(ApiEndpoints.jobById(jobId));
    return JobDetailModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<Map<String, dynamic>> applyToJob(
    String jobId, {
    String? cvFileId,
  }) async {
    final query = <String, dynamic>{
      // ignore: use_null_aware_elements
      if (cvFileId != null) 'cv_file_id': cvFileId,
    };
    final data = await apiClient.post(
      ApiEndpoints.jobApply(jobId),
      queryParameters: query,
      data: <String, dynamic>{},
    );
    return (data as Map).cast<String, dynamic>();
  }

  @override
  Future<bool> withdrawJob(String jobId) async {
    final data = await apiClient.post(
      ApiEndpoints.jobWithdraw(jobId),
      data: <String, dynamic>{},
    );
    if (data is Map && data['success'] != null) {
      return data['success'] as bool;
    }
    return true;
  }

  @override
  Future<bool> saveJob(String jobId) async {
    final data = await apiClient.post(
      ApiEndpoints.jobSave(jobId),
      data: <String, dynamic>{},
    );
    if (data is Map && data['success'] != null) {
      return data['success'] as bool;
    }
    return true;
  }

  @override
  Future<bool> unsaveJob(String jobId) async {
    final data = await apiClient.delete(ApiEndpoints.jobSave(jobId));
    if (data is Map && data['success'] != null) {
      return data['success'] as bool;
    }
    return true;
  }

  @override
  Future<List<String>> getSavedJobIds() async {
    try {
      final data = await apiClient.get(ApiEndpoints.savedJobs);
      if (data is Map && data['results'] is List) {
        return (data['results'] as List)
            .map((e) => (e as Map)['id']?.toString() ?? '')
            .where((id) => id.isNotEmpty)
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
