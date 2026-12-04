import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/job_applications_page.dart';
import '../../domain/repositories/applications_repository.dart';
import '../datasources/applications_remote_data_source.dart';

class ApplicationsRepositoryImpl implements ApplicationsRepository {
  final ApplicationsRemoteDataSource remoteDataSource;

  ApplicationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<JobApplicationsPage> getMyApplications({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final model = await remoteDataSource.getMyApplications(
        status: status,
        page: page,
        pageSize: pageSize,
      );
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }
}
