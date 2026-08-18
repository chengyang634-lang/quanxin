import 'package:equatable/equatable.dart';

import '../model/post.dart';

enum PostListStatus {
  initial,
  loading,
  success,
  failure,
}

final class PostListState extends Equatable {
  const PostListState({
    this.status = PostListStatus.initial,
    this.posts = const [],
    this.errorMessage,
  });

  final PostListStatus status;
  final List<Post> posts;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        posts,
        errorMessage,
      ];
}