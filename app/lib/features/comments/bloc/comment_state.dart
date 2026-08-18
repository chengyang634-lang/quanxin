import 'package:equatable/equatable.dart';

import '../model/comment.dart';

enum CommentStatus {
  initial,
  loading,
  success,
  failure,
}

final class CommentState
    extends Equatable {
  const CommentState({
    this.status = CommentStatus.initial,
    this.comments = const [],
    this.isSubmitting = false,
    this.deletingCommentIds = const [],
    this.errorMessage,
  });

  final CommentStatus status;
  final List<Comment> comments;
  final bool isSubmitting;
  final List<String> deletingCommentIds;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        comments,
        isSubmitting,
        deletingCommentIds,
        errorMessage,
      ];
}