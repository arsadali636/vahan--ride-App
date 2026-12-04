import 'package:flutter_test/flutter_test.dart';
import 'package:doc_connect_app/core/errors/exceptions.dart';
import 'package:doc_connect_app/core/errors/failures.dart';
import 'package:doc_connect_app/features/cme/data/datasources/cme_remote_data_source.dart';
import 'package:doc_connect_app/features/cme/data/models/cme_credit_model.dart';
import 'package:doc_connect_app/features/cme/data/models/cme_summary_model.dart';
import 'package:doc_connect_app/features/cme/data/repositories/cme_repository_impl.dart';

class _FakeCmeRemoteDataSource implements CmeRemoteDataSource {
  bool shouldFailLog = false;
  String? rolledBackFileId;

  @override
  Future<List<CmeCreditModel>> listCredits({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    return const [
      CmeCreditModel(
        id: 'cme-1',
        title: 'Diabetes Management Workshop',
        provider: 'IMA',
        credits: 4.5,
        completionDate: '2024-05-15',
        status: 'VERIFIED',
        certificateFileId: 'file-123',
      ),
    ];
  }

  @override
  Future<CmeCreditModel> logCredit(CmeCreditModel request) async {
    if (shouldFailLog) {
      throw const ServerException(message: 'Internal server error');
    }
    return CmeCreditModel(
      id: 'cme-new',
      title: request.title,
      provider: request.provider,
      credits: request.credits,
      completionDate: request.completionDate,
      status: 'PENDING',
      certificateFileId: request.certificateFileId,
    );
  }

  @override
  Future<CmeSummaryModel> getSummary() async {
    return const CmeSummaryModel(
      totalCredits: 12.5,
      verifiedCredits: 8.0,
      pendingCredits: 4.5,
      totalEntries: 3,
    );
  }

  @override
  Future<void> deleteCredit(String creditId) async {}

  @override
  Future<String> uploadCertificate({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    return 'uploaded-file-uuid';
  }

  @override
  Future<void> deleteFile(String fileId) async {
    rolledBackFileId = fileId;
  }
}

void main() {
  group('CmeCreditModel', () {
    test('serializes and deserializes correctly', () {
      final json = {
        'id': 'cme-100',
        'title': 'Cardiology Advances 2026',
        'provider': 'AIIMS',
        'credits': 6.0,
        'completion_date': '2026-04-10',
        'status': 'VERIFIED',
        'certificate_file_id': 'file-999',
        'created_at': '2026-04-11T10:00:00Z',
      };

      final model = CmeCreditModel.fromJson(json);
      expect(model.id, 'cme-100');
      expect(model.title, 'Cardiology Advances 2026');
      expect(model.credits, 6.0);
      expect(model.status, 'VERIFIED');

      final serialized = model.toJson();
      expect(serialized['title'], 'Cardiology Advances 2026');
      expect(serialized['credits'], 6.0);
      expect(serialized['certificate_file_id'], 'file-999');
    });
  });

  group('CmeRepositoryImpl', () {
    late _FakeCmeRemoteDataSource fakeDataSource;
    late CmeRepositoryImpl repository;

    setUp(() {
      fakeDataSource = _FakeCmeRemoteDataSource();
      repository = CmeRepositoryImpl(remoteDataSource: fakeDataSource);
    });

    test('listCredits returns entity list', () async {
      final credits = await repository.listCredits();
      expect(credits.length, 1);
      expect(credits.first.title, 'Diabetes Management Workshop');
      expect(credits.first.credits, 4.5);
    });

    test('getSummary returns summary statistics', () async {
      final summary = await repository.getSummary();
      expect(summary.totalCredits, 12.5);
      expect(summary.verifiedCredits, 8.0);
      expect(summary.pendingCredits, 4.5);
    });

    test(
      'orphan-file handling: rolls back uploaded file when record creation fails',
      () async {
        fakeDataSource.shouldFailLog = true;

        await expectLater(
          repository.logCredit(
            title: 'Failed Workshop',
            credits: 2.0,
            completionDate: 'invalid-date',
            certificateFileId: 'uploaded-file-uuid',
          ),
          throwsA(isA<ServerFailure>()),
        );

        // Verify that deleteFile was called for the orphaned file
        expect(fakeDataSource.rolledBackFileId, 'uploaded-file-uuid');
      },
    );
  });
}
