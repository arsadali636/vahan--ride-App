import '../entities/doctor_affiliation.dart';
import '../repositories/doctor_profile_repository.dart';

/// Lists the caller's hospital affiliations.
class ListAffiliations {
  final DoctorProfileRepository repository;

  ListAffiliations(this.repository);

  Future<List<DoctorAffiliation>> call() {
    return repository.listAffiliations();
  }
}
