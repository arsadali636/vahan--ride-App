import '../entities/privacy_settings.dart';
import '../repositories/privacy_repository.dart';

class GetPrivacyUseCase {
  final PrivacyRepository repository;

  GetPrivacyUseCase(this.repository);

  Future<PrivacySettings> call() {
    return repository.getPrivacySettings();
  }
}
