import 'package:equatable/equatable.dart';

import '../model/post.dart';

enum PostListStatus {
  initial,
  loading,
  success,
  failure,
}

class PostListState extends Equatable {
  const PostListState({
    this.status =
        PostListStatus.initial,
    this.posts = const [],
    this.hasMore = true,
    this.nextCursor,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final PostListStatus status;

  final List<Post> posts;

  final bool hasMore;

  final String? nextCursor;

  final bool isLoadingMore;

  final String? errorMessage;

  PostListState copyWith({
    PostListStatus? status,
    List<Post>? posts,
    bool? hasMore,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PostListState(
      status:
          status ?? this.status,
      posts:
          posts ?? this.posts,
      hasMore:
          hasMore ?? this.hasMore,
      nextCursor:
          clearNextCursor
              ? null
              : nextCursor ??
                  this.nextCursor,
      isLoadingMore:
          isLoadingMore ??
              this.isLoadingMore,
      errorMessage:
          clearError
              ? null
              : errorMessage ??
                  this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        posts,
        hasMore,
        nextCursor,
        isLoadingMore,
        errorMessage,
      ];
}