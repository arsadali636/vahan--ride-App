import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/feed_category.dart';
import '../../domain/entities/feed_post.dart';

enum FeedStatus {
  initial,
  loading,
  loaded,
  refreshing,
  loadingMore,
  failure,
  empty,
}

class FeedState extends Equatable {
  final FeedStatus status;
  final List<FeedPost> posts;
  final int page;
  final bool hasMore;
  final Failure? error;
  final FeedCategory selectedCategory;
  final Set<String> bookmarkedPostIds;

  const FeedState({
    this.status = FeedStatus.initial,
    this.posts = const [],
    this.page = 0,
    this.hasMore = false,
    this.error,
    this.selectedCategory = FeedCategory.all,
    this.bookmarkedPostIds = const {},
  });

  /// Computes the active posts based on [selectedCategory] and injects
  /// up-to-date [isBookmarked] status from [bookmarkedPostIds].
  List<FeedPost> get filteredPosts {
    final typeFilter = selectedCategory.postType;
    final List<FeedPost> base;
    if (typeFilter == null) {
      base = posts;
    } else {
      base = posts
          .where((p) => p.postType.toUpperCase() == typeFilter)
          .toList();
    }

    if (bookmarkedPostIds.isEmpty) {
      return base;
    }

    return base
        .map((p) => p.copyWith(isBookmarked: bookmarkedPostIds.contains(p.id)))
        .toList();
  }

  bool isBookmarked(String postId) => bookmarkedPostIds.contains(postId);

  FeedState copyWith({
    FeedStatus? status,
    List<FeedPost>? posts,
    int? page,
    bool? hasMore,
    Failure? error,
    bool clearError = false,
    FeedCategory? selectedCategory,
    Set<String>? bookmarkedPostIds,
  }) {
    return FeedState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      error: clearError ? null : (error ?? this.error),
      selectedCategory: selectedCategory ?? this.selectedCategory,
      bookmarkedPostIds: bookmarkedPostIds ?? this.bookmarkedPostIds,
    );
  }

  @override
  List<Object?> get props => [
    status,
    posts,
    page,
    hasMore,
    error,
    selectedCategory,
    bookmarkedPostIds,
  ];
}
