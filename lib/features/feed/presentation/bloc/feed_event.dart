import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../domain/entities/feed_category.dart';

sealed class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

class FeedStarted extends FeedEvent {
  final String? userId;

  const FeedStarted({this.userId});

  @override
  List<Object?> get props => [userId];
}

class FeedLoadMoreRequested extends FeedEvent {
  const FeedLoadMoreRequested();
}

class FeedRefreshRequested extends FeedEvent {
  final String? userId;

  const FeedRefreshRequested({this.userId});

  @override
  List<Object?> get props => [userId];
}

class FeedCategoryChanged extends FeedEvent {
  final FeedCategory category;

  const FeedCategoryChanged(this.category);

  @override
  List<Object?> get props => [category];
}

class FeedPostLiked extends FeedEvent {
  final String postId;

  const FeedPostLiked(this.postId);

  @override
  List<Object?> get props => [postId];
}

class FeedPostBookmarkToggled extends FeedEvent {
  final String postId;
  final String? userId;

  const FeedPostBookmarkToggled(this.postId, {this.userId});

  @override
  List<Object?> get props => [postId, userId];
}

class FeedPostEdited extends FeedEvent {
  final String postId;
  final String content;
  final bool removeImage;
  final File? imageFile;

  const FeedPostEdited({
    required this.postId,
    required this.content,
    this.removeImage = false,
    this.imageFile,
  });

  @override
  List<Object?> get props => [postId, content, removeImage, imageFile];
}

class FeedPostDeleted extends FeedEvent {
  final String postId;

  const FeedPostDeleted({required this.postId});

  @override
  List<Object?> get props => [postId];
}
