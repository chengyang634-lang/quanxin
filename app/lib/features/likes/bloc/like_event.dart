import 'package:equatable/equatable.dart';

sealed class LikeEvent extends Equatable {
  const LikeEvent();

  @override
  List<Object?> get props => [];
}

final class LikeStatusRequested
    extends LikeEvent {
  const LikeStatusRequested({
    required this.postId,
  });

  final String postId;

  @override
  List<Object?> get props => [
        postId,
      ];
}

final class LikeToggled
    extends LikeEvent {
  const LikeToggled({
    required this.postId,
  });

  final String postId;

  @override
  List<Object?> get props => [
        postId,
      ];
}

final class LikeSyncSucceeded
    extends LikeEvent {
  const LikeSyncSucceeded({
    required this.postId,
    required this.isLiked,
    required this.likeCount,
  });

  final String postId;
  final bool isLiked;
  final int likeCount;

  @override
  List<Object?> get props => [
        postId,
        isLiked,
        likeCount,
      ];
}

final class LikeSyncFailed
    extends LikeEvent {
  const LikeSyncFailed({
    required this.postId,
    required this.errorMessage,
  });

  final String postId;
  final String errorMessage;

  @override
  List<Object?> get props => [
        postId,
        errorMessage,
      ];
}