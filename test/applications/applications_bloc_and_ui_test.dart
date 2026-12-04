import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/applications/domain/entities/job_application.dart';
import 'package:doc_connect_app/features/applications/domain/entities/job_applications_page.dart';
import 'package:doc_connect_app/features/applications/domain/repositories/applications_repository.dart';
import 'package:doc_connect_app/features/applications/presentation/bloc/applications_bloc.dart';
import 'package:doc_connect_app/features/applications/presentation/bloc/applications_event.dart';
import 'package:doc_connect_app/features/applications/presentation/bloc/applications_state.dart';
import 'package:doc_connect_app/features/applications/presentation/pages/applications_page.dart';

class _FakeApplicationsRepo implements ApplicationsRepository {
  List<JobApplication> items = const [
    JobApplication(
      applicationId: 'app-1',
      jobId: 'job-101',
      jobTitle: 'Consultant Physician',
      hospitalName: 'Kailash Multi-Specialty Hospital',
      status: 'INTERVIEW',
      appliedAt: '2 days ago',
    ),
    JobApplication(
      applicationId: 'app-2',
      jobId: 'job-102',
      jobTitle: 'General Physician',
      hospitalName: 'City Care Hospital',
      status: 'SHORTLISTED',
      appliedAt: '5 days ago',
    ),
    JobApplication(
      applicationId: 'app-3',
      jobId: 'job-103',
      jobTitle: 'Senior Neurologist',
      hospitalName: 'Apollo Hospital',
      status: 'OFFER',
      appliedAt: '1 week ago',
    ),
  ];

  @override
  Future<JobApplicationsPage> getMyApplications({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    return JobApplicationsPage(results: items, total: items.length, page: page);
  }
}

void main() {
  test('ApplicationsBloc loads and filters applications', () async {
    final repo = _FakeApplicationsRepo();
    final bloc = ApplicationsBloc(repository: repo);

    bloc.add(const ApplicationsLoadRequested());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate<ApplicationsState>(
          (s) => s.status == ApplicationsStatus.loading,
        ),
        predicate<ApplicationsState>(
          (s) =>
              s.status == ApplicationsStatus.loaded &&
              s.applications.length == 3 &&
              s.activeCount == 3 &&
              s.offerCount == 1,
        ),
      ]),
    );

    bloc.add(const ApplicationsFilterChanged('OFFERS'));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate<ApplicationsState>(
          (s) =>
              s.currentFilter == 'OFFERS' &&
              s.filteredApplications.length == 1 &&
              s.filteredApplications.first.jobTitle == 'Senior Neurologist',
        ),
      ]),
    );

    await bloc.close();
  });

  testWidgets('ApplicationsPage renders cards, filter chips and details', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _FakeApplicationsRepo();
    final bloc = ApplicationsBloc(repository: repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(MaterialApp(home: ApplicationsPage(bloc: bloc)));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('My Job Applications'), findsOneWidget);
    expect(find.text('Consultant Physician'), findsOneWidget);
    expect(find.text('Kailash Multi-Specialty Hospital'), findsOneWidget);
    expect(find.text('INTERVIEW'), findsOneWidget);
    expect(find.text('Active (3)'), findsOneWidget);
    expect(find.text('Offers (1)'), findsOneWidget);

    // Tap on card to open details
    await tester.tap(find.text('Consultant Physician'));
    await tester.pumpAndSettle();

    expect(find.text('Current Status'), findsOneWidget);
    expect(find.text('Application ID'), findsOneWidget);
  });
}
