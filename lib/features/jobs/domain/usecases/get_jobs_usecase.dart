import '../entities/job_item.dart';
import '../repositories/jobs_repository.dart';

class GetJobsUseCase {
  final JobsRepository repository;

  GetJobsUseCase(this.repository);

  Future<List<JobItem>> call({
    String? search,
    String? jobType,
    String? city,
    bool? isUrgent,
    int page = 1,
    int pageSize = 20,
  }) async {
    return await repository.getJobs(
      search: search,
      jobType: jobType,
      city: city,
      isUrgent: isUrgent,
      page: page,
      pageSize: pageSize,
    );
  }
}
