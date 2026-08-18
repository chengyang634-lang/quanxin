import 'package:equatable/equatable.dart';

sealed class EditPostEvent extends Equatable {
  const EditPostEvent();

  @override
  List<Object?> get props => [];
}

final class EditPostSubmitted
    extends EditPostEvent {
  const EditPostSubmitted({
    required this.postId,
    required this.title,
    required this.content,
  });

  final String postId;
  final String title;
  final String content;

  @override
  List<Object?> get props => [
        postId,
        title,
        content,
      ];
}