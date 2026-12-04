import '../entities/job_detail.dart';
import '../entities/job_item.dart';

abstract class JobsRepository {
  Future<List<JobItem>> getJobs({
    String? search,
    String? jobType,
    String? city,
    bool? isUrgent,
    int page = 1,
    int pageSize = 20,
  });

  Future<JobDetail> getJobDetail(String jobId);

  Future<bool> applyToJob(String jobId, {String? cvFileId});

  Future<bool> withdrawJob(String jobId);

  Future<bool> saveJob(String jobId);

  Future<bool> unsaveJob(String jobId);

  Future<List<String>> getSavedJobIds();
}
