import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/features/applications/data/datasources/applications_remote_data_source.dart';
import 'package:doc_connect_app/features/applications/data/models/job_application_model.dart';
import 'package:doc_connect_app/features/applications/data/models/job_applications_response_model.dart';
import 'package:doc_connect_app/features/applications/data/repositories/applications_repository_impl.dart';

class _FakeApplicationsRemoteDataSource
    implements ApplicationsRemoteDataSource {
  @override
  Future<JobApplicationsResponseModel> getMyApplications({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    return const JobApplicationsResponseModel(
      total: 3,
      page: 1,
      results: [
        JobApplicationModel(
          applicationId: 'app-1',
          jobId: 'job-1',
          jobTitle: 'Consultant Physician',
          hospitalName: 'Kailash Multi-Specialty Hospital',
          status: 'INTERVIEW',
          appliedAt: '2026-10-30T10:00:00Z',
        ),
        JobApplicationModel(
          applicationId: 'app-2',
          jobId: 'job-2',
          jobTitle: 'General Physician',
          hospitalName: 'City Care Hospital',
          status: 'SHORTLISTED',
          appliedAt: '2026-10-28T09:00:00Z',
        ),
        JobApplicationModel(
          applicationId: 'app-3',
          jobId: 'job-3',
          jobTitle: 'Internal Medicine Specialist',
          hospitalName: 'Metro Health Hospital',
          status: 'OFFER',
          appliedAt: '2026-10-25T11:00:00Z',
        ),
      ],
    );
  }
}

void main() {
  group('JobApplication Contracts & Status Mapping', () {
    test(
      'JobApplicationModel preserves exact backend status without mapping OFFER to HIRED',
      () {
        final json = {
          'application_id': 'app-offer',
          'job_id': 'job-offer',
          'job_title': 'Senior Cardiologist',
          'hospital_name': 'Apollo Hospital',
          'status': 'OFFER',
          'applied_at': '2026-10-20T08:00:00Z',
        };

        final model = JobApplicationModel.fromJson(json);
        final entity = model.toEntity();

        // Verified constraint: OFFER remains OFFER and is active; never morphed to HIRED
        expect(entity.status, 'OFFER');
        expect(entity.status, isNot('HIRED'));
        expect(entity.isActive, isTrue);
        expect(entity.isClosed, isFalse);
      },
    );

    test(
      'JobApplicationsResponseModel parses pagination and items correctly',
      () {
        final json = {
          'total': 15,
          'page': 2,
          'results': [
            {
              'application_id': 'app-20',
              'job_id': 'job-20',
              'job_title': 'Consultant',
              'hospital_name': 'Max Hospital',
              'status': 'APPLIED',
              'applied_at': '2026-10-15T00:00:00Z',
            },
          ],
        };

        final model = JobApplicationsResponseModel.fromJson(json);
        expect(model.total, 15);
        expect(model.page, 2);
        expect(model.results.length, 1);
        expect(model.results.first.status, 'APPLIED');
      },
    );

    test(
      'ApplicationsRepositoryImpl returns domain JobApplicationsPage',
      () async {
        final repo = ApplicationsRepositoryImpl(
          remoteDataSource: _FakeApplicationsRemoteDataSource(),
        );

        final page = await repo.getMyApplications();
        expect(page.total, 3);
        expect(page.results.length, 3);
        expect(page.results.first.jobTitle, 'Consultant Physician');
      },
    );
  });
}
