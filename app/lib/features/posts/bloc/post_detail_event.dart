import 'package:equatable/equatable.dart';

sealed class PostDetailEvent extends Equatable {
  const PostDetailEvent();

  @override
  List<Object?> get props => [];
}

final class PostDetailRequested
    extends PostDetailEvent {
  const PostDetailRequested({
    required this.postId,
  });

  final String postId;

  @override
  List<Object?> get props => [
        postId,
      ];
}

final class PostDeleteRequested
    extends PostDetailEvent {
  const PostDeleteRequested({
    required this.postId,
  });

  final String postId;

  @override
  List<Object?> get props => [
        postId,
      ];
}