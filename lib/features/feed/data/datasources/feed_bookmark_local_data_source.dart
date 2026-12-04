import 'dart:convert';

import '../../../../core/storage/secure_storage_service.dart';

/// Local data source for persisting doctor feed bookmarks in secure storage.
///
/// Bookmarks are strictly isolated by authenticated user (`feed_bookmarks_user_$userId`)
/// and restored across app restarts without making unverified server calls.
abstract class FeedBookmarkLocalDataSource {
  Future<Set<String>> getBookmarkedPostIds(String userId);

  Future<bool> toggleBookmark(String userId, String postId);

  Future<bool> isBookmarked(String userId, String postId);
}

class FeedBookmarkLocalDataSourceImpl implements FeedBookmarkLocalDataSource {
  final SecureStorageService _secureStorage;

  FeedBookmarkLocalDataSourceImpl({required SecureStorageService secureStorage})
    : _secureStorage = secureStorage;

  String _userKey(String userId) => 'feed_bookmarks_user_${userId.trim()}';

  @override
  Future<Set<String>> getBookmarkedPostIds(String userId) async {
    if (userId.trim().isEmpty) return const {};

    try {
      final raw = await _secureStorage.read(_userKey(userId));
      if (raw == null || raw.isEmpty) return const {};
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toSet();
      }
    } catch (_) {
      // Safe fallback on corrupted payload
    }
    return const {};
  }

  @override
  Future<bool> toggleBookmark(String userId, String postId) async {
    if (userId.trim().isEmpty || postId.trim().isEmpty) return false;

    final currentSet = (await getBookmarkedPostIds(userId)).toSet();
    final bool nowBookmarked;
    if (currentSet.contains(postId)) {
      currentSet.remove(postId);
      nowBookmarked = false;
    } else {
      currentSet.add(postId);
      nowBookmarked = true;
    }

    await _secureStorage.write(
      _userKey(userId),
      jsonEncode(currentSet.toList()),
    );
    return nowBookmarked;
  }

  @override
  Future<bool> isBookmarked(String userId, String postId) async {
    final bookmarks = await getBookmarkedPostIds(userId);
    return bookmarks.contains(postId);
  }
}
