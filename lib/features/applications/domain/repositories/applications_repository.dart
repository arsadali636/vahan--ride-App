import '../entities/job_applications_page.dart';

abstract class ApplicationsRepository {
  Future<JobApplicationsPage> getMyApplications({
    String? status,
    int page = 1,
    int pageSize = 20,
  });
}
