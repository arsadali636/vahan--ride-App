import 'package:flutter_test/flutter_test.dart';

import 'package:doc_connect_app/core/storage/secure_storage_service.dart';
import 'package:doc_connect_app/features/feed/data/datasources/feed_bookmark_local_data_source.dart';
import 'package:doc_connect_app/features/feed/domain/entities/feed_category.dart';
import 'package:doc_connect_app/features/feed/domain/entities/feed_post.dart';
import 'package:doc_connect_app/features/feed/domain/usecases/bookmark_usecases.dart';
import 'package:doc_connect_app/features/feed/domain/usecases/get_feed_posts_usecase.dart';
import 'package:doc_connect_app/features/feed/domain/usecases/post_management_usecases.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/feed_bloc.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/feed_event.dart';
import 'package:doc_connect_app/features/feed/presentation/bloc/feed_state.dart';

import '../helpers/fake_feed_repository.dart';

class InMemorySecureStorage implements SecureStorageService {
  final Map<String, String> data = {};

  @override
  Future<void> clear() async => data.clear();

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

void main() {
  group('FeedCategory mapping', () {
    test('maps categories correctly to verified backend post types', () {
      expect(FeedCategory.all.postType, isNull);
      expect(FeedCategory.clinicalCases.postType, 'CASE');
      expect(FeedCategory.researchArticles.postType, 'ARTICLE');
      expect(FeedCategory.mediaScans.postType, 'PHOTO');
      expect(FeedCategory.updates.postType, 'UPDATE');
    });

    test('FeedState.filteredPosts filters posts based on selectedCategory', () {
      const post1 = FeedPost(
        id: '1',
        author: 'Dr. A',
        authorId: 'doc-1',
        headline: 'Physician',
        initials: 'DA',
        color: '#0066FF',
        postType: 'CASE',
        postTypeDisplay: 'Clinical Case',
        content: 'Case discussion',
        likeCount: 5,
        commentCount: 1,
        liked: false,
        isMine: false,
        createdAt: '2026-03-30T10:00:00Z',
      );
      const post2 = FeedPost(
        id: '2',
        author: 'Dr. B',
        authorId: 'doc-2',
        headline: 'Surgeon',
        initials: 'DB',
        color: '#10B981',
        postType: 'ARTICLE',
        postTypeDisplay: 'Article',
        content: 'Article review',
        likeCount: 10,
        commentCount: 2,
        liked: false,
        isMine: false,
        createdAt: '2026-03-30T11:00:00Z',
      );
      const post3 = FeedPost(
        id: '3',
        author: 'Dr. C',
        authorId: 'doc-3',
        headline: 'Radiologist',
        initials: 'DC',
        color: '#7C3AED',
        postType: 'PHOTO',
        postTypeDisplay: 'Media',
        content: 'Scan image',
        likeCount: 2,
        commentCount: 0,
        liked: false,
        isMine: false,
        createdAt: '2026-03-30T12:00:00Z',
      );

      final stateAll = const FeedState(
        posts: [post1, post2, post3],
        selectedCategory: FeedCategory.all,
      );
      expect(stateAll.filteredPosts.length, 3);

      final stateCases = const FeedState(
        posts: [post1, post2, post3],
        selectedCategory: FeedCategory.clinicalCases,
      );
      expect(stateCases.filteredPosts.length, 1);
      expect(stateCases.filteredPosts.first.id, '1');

      final stateArticles = const FeedState(
        posts: [post1, post2, post3],
        selectedCategory: FeedCategory.researchArticles,
      );
      expect(stateArticles.filteredPosts.length, 1);
      expect(stateArticles.filteredPosts.first.id, '2');

      final stateMedia = const FeedState(
        posts: [post1, post2, post3],
        selectedCategory: FeedCategory.mediaScans,
      );
      expect(stateMedia.filteredPosts.length, 1);
      expect(stateMedia.filteredPosts.first.id, '3');

      final stateUpdates = const FeedState(
        posts: [post1, post2, post3],
        selectedCategory: FeedCategory.updates,
      );
      expect(stateUpdates.filteredPosts.length, 0);
    });
  });

  group('FeedBookmarkLocalDataSource', () {
    late InMemorySecureStorage storage;
    late FeedBookmarkLocalDataSourceImpl dataSource;

    setUp(() {
      storage = InMemorySecureStorage();
      dataSource = FeedBookmarkLocalDataSourceImpl(secureStorage: storage);
    });

    test('isolates bookmarks by authenticated user', () async {
      await dataSource.toggleBookmark('user-1', 'post-100');
      await dataSource.toggleBookmark('user-1', 'post-101');
      await dataSource.toggleBookmark('user-2', 'post-200');

      final user1Bookmarks = await dataSource.getBookmarkedPostIds('user-1');
      final user2Bookmarks = await dataSource.getBookmarkedPostIds('user-2');

      expect(user1Bookmarks, containsAll(['post-100', 'post-101']));
      expect(user1Bookmarks, isNot(contains('post-200')));
      expect(user2Bookmarks, contains('post-200'));
      expect(user2Bookmarks, isNot(contains('post-100')));
    });

    test('toggling bookmark twice removes the post', () async {
      final firstToggle = await dataSource.toggleBookmark('u1', 'p1');
      expect(firstToggle, isTrue);
      expect(await dataSource.isBookmarked('u1', 'p1'), isTrue);

      final secondToggle = await dataSource.toggleBookmark('u1', 'p1');
      expect(secondToggle, isFalse);
      expect(await dataSource.isBookmarked('u1', 'p1'), isFalse);
    });
  });

  group('FeedBloc category & bookmark events', () {
    late FakeFeedRepository repository;
    late FeedBloc bloc;

    setUp(() {
      repository = FakeFeedRepository();
      bloc = FeedBloc(
        getFeedPosts: GetFeedPosts(repository),
        createPost: CreatePost(repository),
        likePost: LikePost(repository),
        editPost: EditPost(repository),
        deletePost: DeletePost(repository),
        getBookmarkedPostIds: GetBookmarkedPostIds(repository),
        toggleBookmarkPost: ToggleBookmarkPost(repository),
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('FeedCategoryChanged updates selectedCategory in state', () async {
      expect(bloc.state.selectedCategory, FeedCategory.all);

      bloc.add(const FeedCategoryChanged(FeedCategory.clinicalCases));
      await expectLater(
        bloc.stream,
        emits(
          predicate<FeedState>(
            (s) => s.selectedCategory == FeedCategory.clinicalCases,
          ),
        ),
      );
    });

    test('FeedPostBookmarkToggled optimistically toggles bookmark', () async {
      bloc.add(const FeedPostBookmarkToggled('post-1', userId: 'doc-1'));
      await expectLater(
        bloc.stream,
        emits(
          predicate<FeedState>((s) => s.bookmarkedPostIds.contains('post-1')),
        ),
      );

      bloc.add(const FeedPostBookmarkToggled('post-1', userId: 'doc-1'));
      await expectLater(
        bloc.stream,
        emits(
          predicate<FeedState>((s) => !s.bookmarkedPostIds.contains('post-1')),
        ),
      );
    });

    test('FeedPostLiked is preserved across subsequent FeedPostEdited', () async {
      bloc.add(const FeedStarted());
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<FeedState>((s) => s.status == FeedStatus.loaded)),
      );

      final firstPost = bloc.state.posts.first;
      final initialLiked = firstPost.liked;

      bloc.add(FeedPostLiked(firstPost.id));
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<FeedState>(
            (s) => s.posts.firstWhere((p) => p.id == firstPost.id).liked != initialLiked,
          ),
        ),
      );

      bloc.add(FeedPostEdited(postId: firstPost.id, content: 'Updated content'));
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<FeedState>(
            (s) {
              final updated = s.posts.firstWhere((p) => p.id == firstPost.id);
              return updated.content == 'Updated content' &&
                  updated.liked != initialLiked;
            },
          ),
        ),
      );
    });
  });
}
