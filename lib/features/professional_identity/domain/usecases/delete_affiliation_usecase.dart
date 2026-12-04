import '../repositories/doctor_profile_repository.dart';

/// Deletes a hospital affiliation by its id.
class DeleteAffiliation {
  final DoctorProfileRepository repository;

  DeleteAffiliation(this.repository);

  Future<void> call(String affiliationId) {
    return repository.deleteAffiliation(affiliationId);
  }
}
