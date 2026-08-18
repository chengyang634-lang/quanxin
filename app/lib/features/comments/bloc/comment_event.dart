import 'package:equatable/equatable.dart';

sealed class CommentEvent
    extends Equatable {
  const CommentEvent();

  @override
  List<Object?> get props => [];
}

final class CommentListRequested
    extends CommentEvent {
  const CommentListRequested({
    required this.postId,
  });

  final String postId;

  @override
  List<Object?> get props => [
        postId,
      ];
}

final class CommentSubmitted
    extends CommentEvent {
  const CommentSubmitted({
    required this.postId,
    required this.content,
  });

  final String postId;
  final String content;

  @override
  List<Object?> get props => [
        postId,
        content,
      ];
}

final class CommentDeleteRequested
    extends CommentEvent {
  const CommentDeleteRequested({
    required this.commentId,
  });

  final String commentId;

  @override
  List<Object?> get props => [
        commentId,
      ];
}