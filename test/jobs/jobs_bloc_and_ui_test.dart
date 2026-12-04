import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/features/jobs/domain/entities/job_detail.dart';
import 'package:doc_connect_app/features/jobs/domain/entities/job_item.dart';
import 'package:doc_connect_app/features/jobs/domain/repositories/jobs_repository.dart';
import 'package:doc_connect_app/features/jobs/presentation/bloc/jobs_bloc.dart';
import 'package:doc_connect_app/features/jobs/presentation/bloc/jobs_event.dart';
import 'package:doc_connect_app/features/jobs/presentation/bloc/jobs_state.dart';
import 'package:doc_connect_app/features/jobs/presentation/pages/job_detail_page.dart';
import 'package:doc_connect_app/features/jobs/presentation/pages/jobs_page.dart';
import 'package:doc_connect_app/features/jobs/presentation/widgets/job_card.dart';

class _FakeJobsRepository implements JobsRepository {
  List<JobItem> jobs = [
    const JobItem(
      id: 'job-1',
      title: 'Pediatric Specialist',
      hospitalName: 'Fortis Healthcare Mumbai',
      city: 'Mumbai',
      state: 'Maharashtra',
      jobType: 'FULL_TIME',
      salaryMin: '100000',
      salaryMax: '180000',
      isUrgent: false,
      publishedAt: '2026-10-15T10:00:00Z',
    ),
    const JobItem(
      id: 'job-2',
      title: 'Locum Anesthesiologist',
      hospitalName: 'Apollo Hospitals Delhi',
      city: 'Delhi',
      state: 'Delhi',
      jobType: 'LOCUM',
      salaryMin: '8000',
      salaryMax: '15000',
      isUrgent: true,
      publishedAt: '2026-10-15T12:00:00Z',
    ),
  ];

  JobDetail jobDetail = const JobDetail(
    id: 'job-1',
    title: 'Pediatric Specialist',
    hospitalId: 'hosp-1',
    hospitalName: 'Fortis Healthcare Mumbai',
    city: 'Mumbai',
    state: 'Maharashtra',
    jobType: 'FULL_TIME',
    shiftType: 'Day',
    salaryMin: '100000',
    salaryMax: '180000',
    experienceMinYears: 2,
    isUrgent: false,
    description: 'Looking for a dedicated Pediatric Specialist.',
    requirements: 'MBBS, MD in Pediatrics.',
    positions: 2,
  );

  final Set<String> savedIds = {};
  final Set<String> appliedIds = {};

  @override
  Future<List<JobItem>> getJobs({
    String? search,
    String? jobType,
    String? city,
    bool? isUrgent,
    int page = 1,
    int pageSize = 20,
  }) async {
    return jobs.where((j) {
      if (search != null &&
          search.isNotEmpty &&
          !j.title.toLowerCase().contains(search.toLowerCase())) {
        return false;
      }
      if (jobType != null &&
          jobType != 'ALL' &&
          j.jobType.toUpperCase() != jobType.toUpperCase()) {
        return false;
      }
      if (city != null &&
          city.isNotEmpty &&
          !j.city.toLowerCase().contains(city.toLowerCase())) {
        return false;
      }
      if (isUrgent != null && isUrgent && !j.isUrgent) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<JobDetail> getJobDetail(String jobId) async => jobDetail;

  @override
  Future<bool> applyToJob(String jobId, {String? cvFileId}) async {
    appliedIds.add(jobId);
    return true;
  }

  @override
  Future<bool> withdrawJob(String jobId) async {
    appliedIds.remove(jobId);
    return true;
  }

  @override
  Future<bool> saveJob(String jobId) async {
    savedIds.add(jobId);
    return true;
  }

  @override
  Future<bool> unsaveJob(String jobId) async {
    savedIds.remove(jobId);
    return true;
  }

  @override
  Future<List<String>> getSavedJobIds() async => savedIds.toList();
}

void main() {
  group('JobsBloc', () {
    test('loads jobs and saved job IDs', () async {
      final repo = _FakeJobsRepository();
      final bloc = JobsBloc(repository: repo);
      addTearDown(bloc.close);

      bloc.add(const JobsLoadRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<dynamic>((s) => s.isLoading == true),
          predicate<dynamic>((s) => s.jobs.length == 2),
        ]),
      );
    });

    test('filters jobs by category', () async {
      final repo = _FakeJobsRepository();
      final bloc = JobsBloc(repository: repo);
      addTearDown(bloc.close);

      bloc.add(const JobsLoadRequested());
      await bloc.stream.firstWhere((s) => s.jobs.length == 2);

      bloc.add(const JobsCategoryChanged('LOCUM_VISITING'));
      await bloc.stream.firstWhere(
        (s) =>
            s.activeCategory == 'LOCUM_VISITING' &&
            s.status == JobsStatus.loaded,
      );
      expect(bloc.state.jobs.length, 1);
      expect(bloc.state.jobs.first.title, 'Locum Anesthesiologist');
    });

    test('toggles job save state', () async {
      final repo = _FakeJobsRepository();
      final bloc = JobsBloc(repository: repo);
      addTearDown(bloc.close);

      bloc.add(const JobsLoadRequested());
      await bloc.stream.firstWhere((s) => s.jobs.length == 2);

      bloc.add(const JobSaveToggled('job-1'));
      await bloc.stream.firstWhere((s) => s.savedJobIds.contains('job-1'));
      expect(bloc.state.savedJobIds.contains('job-1'), isTrue);

      bloc.add(const JobSaveToggled('job-1'));
      await bloc.stream.firstWhere((s) => !s.savedJobIds.contains('job-1'));
      expect(bloc.state.savedJobIds.contains('job-1'), isFalse);
    });
  });

  group('Jobs UI', () {
    testWidgets('JobsPage renders search bar, category chips and job cards', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeJobsRepository();
      final bloc = JobsBloc(repository: repo);
      addTearDown(bloc.close);

      bloc.add(const JobsLoadRequested());
      await tester.pumpWidget(MaterialApp(home: JobsPage(bloc: bloc)));
      await tester.pumpAndSettle();

      expect(find.text('Opportunities'), findsOneWidget);
      expect(find.text('All Jobs'), findsOneWidget);
      expect(find.text('Locum / Visiting'), findsOneWidget);
      expect(find.text('Full Time'), findsWidgets);
      expect(find.text('Part Time'), findsOneWidget);
      expect(find.text('🔴 Urgent'), findsOneWidget);
      expect(find.text('2 Jobs Found'), findsOneWidget);
      expect(find.text('Pediatric Specialist'), findsOneWidget);
      expect(find.text('Locum Anesthesiologist'), findsOneWidget);
      expect(find.byType(JobCard), findsNWidgets(2));
    });

    testWidgets('JobDetailPage renders details and allows apply and save', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = _FakeJobsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: JobDetailPage(jobId: 'job-1', repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pediatric Specialist'), findsWidgets);
      expect(find.text('Fortis Healthcare Mumbai'), findsWidgets);
      expect(find.text('About the Role'), findsOneWidget);
      expect(find.text('Requirements & Qualifications'), findsOneWidget);
      expect(find.text('Apply Now'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);

      await tester.tap(find.text('Apply Now'));
      await tester.pumpAndSettle();

      expect(find.text('Apply for Position'), findsOneWidget);
      await tester.tap(find.text('Submit Application'));
      await tester.pumpAndSettle();

      expect(find.text('Application Submitted'), findsOneWidget);
    });
  });
}
