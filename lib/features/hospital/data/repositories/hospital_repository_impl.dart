import 'package:doc_connect_app/features/availability/domain/entities/shift_requirement.dart';
import 'package:doc_connect_app/features/hospital/data/datasources/hospital_remote_data_source.dart';
import 'package:doc_connect_app/features/hospital/data/models/hospital_model.dart';
import 'package:doc_connect_app/features/hospital/domain/repositories/hospital_repository.dart';

class HospitalRepositoryImpl implements HospitalRepository {
  final HospitalRemoteDataSource remoteDataSource;

  HospitalRepositoryImpl({required this.remoteDataSource});

  @override
  Future<HospitalModel> getHospitalProfile() =>
      remoteDataSource.getHospitalProfile();

  @override
  Future<List<HospitalCandidateModel>> getCandidates({int page = 1}) =>
      remoteDataSource.getCandidates(page: page);

  @override
  Future<List<ShiftRequirement>> getMyShiftRequirements() async {
    final models = await remoteDataSource.getMyShiftRequirements();
    return models.map((m) => m.toEntity()).toList();
  }
}
