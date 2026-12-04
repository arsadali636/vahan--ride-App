import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/job_detail.dart';
import '../../domain/entities/job_item.dart';
import '../../domain/repositories/jobs_repository.dart';
import '../datasources/jobs_remote_data_source.dart';

class JobsRepositoryImpl implements JobsRepository {
  final JobsRemoteDataSource remoteDataSource;

  JobsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<JobItem>> getJobs({
    String? search,
    String? jobType,
    String? city,
    bool? isUrgent,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await remoteDataSource.getJobs(
        search: search,
        jobType: jobType,
        city: city,
        isUrgent: isUrgent,
        page: page,
        pageSize: pageSize,
      );
      return response.results.map((m) => m.toEntity()).toList();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<JobDetail> getJobDetail(String jobId) async {
    try {
      final model = await remoteDataSource.getJobDetail(jobId);
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> applyToJob(String jobId, {String? cvFileId}) async {
    try {
      final res = await remoteDataSource.applyToJob(jobId, cvFileId: cvFileId);
      return res['success'] == true;
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> withdrawJob(String jobId) async {
    try {
      return await remoteDataSource.withdrawJob(jobId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> saveJob(String jobId) async {
    try {
      return await remoteDataSource.saveJob(jobId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<bool> unsaveJob(String jobId) async {
    try {
      return await remoteDataSource.unsaveJob(jobId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<List<String>> getSavedJobIds() async {
    try {
      return await remoteDataSource.getSavedJobIds();
    } catch (_) {
      return [];
    }
  }
}
