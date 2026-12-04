import '../entities/conversation.dart';
import '../repositories/messaging_repository.dart';

class GetMessagingUseCase {
  final MessagingRepository repository;

  GetMessagingUseCase(this.repository);

  Future<List<Conversation>> call() {
    return repository.getConversations();
  }
}
