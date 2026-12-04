import 'package:doc_connect_app/features/availability/domain/entities/shift_requirement.dart';
import 'package:doc_connect_app/features/hospital/data/models/hospital_model.dart';

abstract class HospitalRepository {
  Future<HospitalModel> getHospitalProfile();
  Future<List<HospitalCandidateModel>> getCandidates({int page = 1});
  Future<List<ShiftRequirement>> getMyShiftRequirements();
}
