import 'package:equatable/equatable.dart';

enum LikeStatus {
  initial,
  loading,
  success,
  failure,
}

final class LikeState extends Equatable {
  const LikeState({
    this.status = LikeStatus.initial,
    this.isLiked = false,
    this.likeCount = 0,
    this.isUpdating = false,
    this.errorMessage,
  });

  final LikeStatus status;
  final bool isLiked;
  final int likeCount;
  final bool isUpdating;
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        isLiked,
        likeCount,
        isUpdating,
        errorMessage,
      ];
}