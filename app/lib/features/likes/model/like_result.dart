import 'package:equatable/equatable.dart';

class LikeResult extends Equatable {
  const LikeResult({
    required this.isLiked,
    required this.likeCount,
  });

  final bool isLiked;
  final int likeCount;

  factory LikeResult.fromJson(
    Map<String, dynamic> json,
  ) {
    return LikeResult(
      isLiked: json['isLiked'] as bool,
      likeCount: json['likeCount'] as int,
    );
  }

  @override
  List<Object?> get props => [
        isLiked,
        likeCount,
      ];
}