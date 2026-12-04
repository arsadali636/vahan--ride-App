import '../entities/cme_credit.dart';
import '../entities/cme_summary.dart';

abstract class CmeRepository {
  Future<List<CmeCredit>> listCredits({
    String? status,
    int page = 1,
    int pageSize = 20,
  });

  Future<CmeCredit> logCredit({
    required String title,
    required double credits,
    required String completionDate,
    String? provider,
    String? eventId,
    String? certificateFileId,
  });

  Future<CmeSummary> getSummary();

  Future<void> deleteCredit(String creditId);

  /// Uploads a certificate and handles orphan file rollback if record creation fails.
  Future<String> uploadCertificate({
    required List<int> bytes,
    required String filename,
    required String contentType,
  });

  Future<void> rollbackUploadedFile(String fileId);
}
