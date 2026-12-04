import '../entities/doctor_affiliation.dart';
import '../repositories/doctor_profile_repository.dart';

/// Adds a hospital affiliation for the caller.
class AddAffiliation {
  final DoctorProfileRepository repository;

  AddAffiliation(this.repository);

  Future<DoctorAffiliation> call({
    required String hospitalName,
    required String role,
    String? startDate,
    String? endDate,
    bool isCurrent = false,
  }) {
    return repository.addAffiliation(
      hospitalName: hospitalName,
      role: role,
      startDate: startDate,
      endDate: endDate,
      isCurrent: isCurrent,
    );
  }
}
