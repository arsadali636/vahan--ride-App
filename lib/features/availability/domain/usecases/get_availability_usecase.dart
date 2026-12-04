import '../entities/availability_item.dart';
import '../repositories/availability_repository.dart';

class GetAvailabilityUseCase {
  final AvailabilityRepository repository;

  GetAvailabilityUseCase(this.repository);

  Future<List<AvailabilityItem>> call({bool? isActive}) {
    return repository.listMyAvailabilities(isActive: isActive);
  }
}
