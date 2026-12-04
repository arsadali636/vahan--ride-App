import 'package:dio/dio.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/cme_credit_model.dart';
import '../models/cme_summary_model.dart';

abstract class CmeRemoteDataSource {
  Future<List<CmeCreditModel>> listCredits({
    String? status,
    int page = 1,
    int pageSize = 20,
  });

  Future<CmeCreditModel> logCredit(CmeCreditModel request);

  Future<CmeSummaryModel> getSummary();

  Future<void> deleteCredit(String creditId);

  Future<String> uploadCertificate({
    required List<int> bytes,
    required String filename,
    required String contentType,
  });

  Future<void> deleteFile(String fileId);
}

class CmeRemoteDataSourceImpl implements CmeRemoteDataSource {
  final ApiClient apiClient;

  CmeRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<CmeCreditModel>> listCredits({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      if (status != null && status.isNotEmpty) 'status': status,
    };

    final data = await apiClient.get(
      ApiEndpoints.cmeCredits,
      queryParameters: queryParams,
    );

    return (data as List? ?? const [])
        .map((e) => CmeCreditModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  @override
  Future<CmeCreditModel> logCredit(CmeCreditModel request) async {
    final data = await apiClient.post(
      ApiEndpoints.cmeCredits,
      data: request.toJson(),
    );
    return CmeCreditModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<CmeSummaryModel> getSummary() async {
    final data = await apiClient.get(ApiEndpoints.cmeCreditsSummary);
    return CmeSummaryModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<void> deleteCredit(String creditId) async {
    await apiClient.delete(ApiEndpoints.cmeCreditById(creditId));
  }

  @override
  Future<String> uploadCertificate({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: DioMediaType.parse(contentType),
      ),
    });

    final data = await apiClient.post(ApiEndpoints.filesUpload, data: formData);

    if (data is Map && data['id'] != null) {
      return data['id'].toString();
    }
    throw StateError('Invalid upload response: missing file id');
  }

  @override
  Future<void> deleteFile(String fileId) async {
    await apiClient.delete(ApiEndpoints.fileById(fileId));
  }
}
