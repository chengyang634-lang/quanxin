import 'package:equatable/equatable.dart';

import '../model/post.dart';

enum PostDetailStatus {
  initial,
  loading,
  success,
  deleting,
  deleted,
  failure,
}

final class PostDetailState extends Equatable {
  const PostDetailState({
    this.status = PostDetailStatus.initial,
    this.post,
    this.errorMessage,
  });

  final PostDetailStatus status;
  final Post? post;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        post,
        errorMessage,
      ];
}