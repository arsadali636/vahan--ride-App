import '../repositories/feed_repository.dart';

class GetBookmarkedPostIds {
  final FeedRepository _repository;

  const GetBookmarkedPostIds(this._repository);

  Future<Set<String>> call({required String userId}) {
    return _repository.getBookmarkedPostIds(userId: userId);
  }
}

class ToggleBookmarkPost {
  final FeedRepository _repository;

  const ToggleBookmarkPost(this._repository);

  Future<bool> call({required String userId, required String postId}) {
    return _repository.toggleBookmark(userId: userId, postId: postId);
  }
}
