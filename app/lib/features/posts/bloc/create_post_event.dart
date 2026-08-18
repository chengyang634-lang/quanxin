import 'package:equatable/equatable.dart';

sealed class CreatePostEvent
    extends Equatable {
  const CreatePostEvent();

  @override
  List<Object?> get props => [];
}

final class CreatePostSubmitted
    extends CreatePostEvent {
  const CreatePostSubmitted({
    required this.title,
    required this.content,
  });

  final String title;
  final String content;

  @override
  List<Object?> get props => [
        title,
        content,
      ];
}