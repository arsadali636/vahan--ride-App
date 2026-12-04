import '../../../../core/errors/error_mapper.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/cme_credit.dart';
import '../../domain/entities/cme_summary.dart';
import '../../domain/repositories/cme_repository.dart';
import '../datasources/cme_remote_data_source.dart';
import '../models/cme_credit_model.dart';

class CmeRepositoryImpl implements CmeRepository {
  final CmeRemoteDataSource remoteDataSource;

  CmeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<CmeCredit>> listCredits({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final models = await remoteDataSource.listCredits(
        status: status,
        page: page,
        pageSize: pageSize,
      );
      return models.map((m) => m.toEntity()).toList();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<CmeCredit> logCredit({
    required String title,
    required double credits,
    required String completionDate,
    String? provider,
    String? eventId,
    String? certificateFileId,
  }) async {
    try {
      final model = await remoteDataSource.logCredit(
        CmeCreditModel(
          title: title,
          credits: credits,
          completionDate: completionDate,
          provider: provider,
          eventId: eventId,
          certificateFileId: certificateFileId,
        ),
      );
      return model.toEntity();
    } on ApiException catch (e) {
      // Orphan file cleanup: if certificate was uploaded but record creation fails,
      // attempt to rollback the orphaned file.
      if (certificateFileId != null && certificateFileId.isNotEmpty) {
        try {
          await remoteDataSource.deleteFile(certificateFileId);
        } catch (_) {
          // Best effort rollback.
        }
      }
      throw FailureMapper.fromApiException(e);
    } catch (e) {
      if (certificateFileId != null && certificateFileId.isNotEmpty) {
        try {
          await remoteDataSource.deleteFile(certificateFileId);
        } catch (_) {}
      }
      rethrow;
    }
  }

  @override
  Future<CmeSummary> getSummary() async {
    try {
      final model = await remoteDataSource.getSummary();
      return model.toEntity();
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> deleteCredit(String creditId) async {
    try {
      await remoteDataSource.deleteCredit(creditId);
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<String> uploadCertificate({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    try {
      return await remoteDataSource.uploadCertificate(
        bytes: bytes,
        filename: filename,
        contentType: contentType,
      );
    } on ApiException catch (e) {
      throw FailureMapper.fromApiException(e);
    }
  }

  @override
  Future<void> rollbackUploadedFile(String fileId) async {
    try {
      await remoteDataSource.deleteFile(fileId);
    } catch (_) {
      // Best effort rollback.
    }
  }
}
