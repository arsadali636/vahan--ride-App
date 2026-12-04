import 'package:doc_connect_app/core/api/api_client.dart';
import 'package:doc_connect_app/core/constants/api_endpoints.dart';
import 'package:doc_connect_app/features/availability/data/models/shift_requirement_model.dart';
import 'package:doc_connect_app/features/hospital/data/models/hospital_model.dart';

abstract class HospitalRemoteDataSource {
  Future<HospitalModel> getHospitalProfile();
  Future<List<HospitalCandidateModel>> getCandidates({int page = 1});
  Future<List<ShiftRequirementModel>> getMyShiftRequirements();
}

class HospitalRemoteDataSourceImpl implements HospitalRemoteDataSource {
  final ApiClient apiClient;

  HospitalRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<HospitalModel> getHospitalProfile() async {
    final data = await apiClient.get(ApiEndpoints.hospitalsMe);
    return HospitalModel.fromJson((data as Map).cast<String, dynamic>());
  }

  @override
  Future<List<HospitalCandidateModel>> getCandidates({int page = 1}) async {
    final data = await apiClient.get(
      ApiEndpoints.hospitalsCandidates,
      queryParameters: {'page': page},
    );
    if (data is Map && data['results'] is List) {
      return (data['results'] as List)
          .map(
            (e) => HospitalCandidateModel.fromJson(
              (e as Map).cast<String, dynamic>(),
            ),
          )
          .toList();
    }
    return [];
  }

  @override
  Future<List<ShiftRequirementModel>> getMyShiftRequirements() async {
    final data = await apiClient.get(ApiEndpoints.shiftsRequirementsMine);
    if (data is List) {
      return data
          .map(
            (e) => ShiftRequirementModel.fromJson(
              (e as Map).cast<String, dynamic>(),
            ),
          )
          .toList();
    }
    if (data is Map && data['results'] is List) {
      return (data['results'] as List)
          .map(
            (e) => ShiftRequirementModel.fromJson(
              (e as Map).cast<String, dynamic>(),
            ),
          )
          .toList();
    }
    return [];
  }
}
