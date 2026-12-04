import '../entities/job_applications_page.dart';
import '../repositories/applications_repository.dart';

class GetApplicationsUseCase {
  final ApplicationsRepository repository;

  GetApplicationsUseCase(this.repository);

  Future<JobApplicationsPage> call({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) {
    return repository.getMyApplications(
      status: status,
      page: page,
      pageSize: pageSize,
    );
  }
}
